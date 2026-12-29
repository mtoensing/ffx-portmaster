#![no_main]

use ffx_engine::{Engine, FORMAT, post::{InternalTarget, ParametersPost, Post}};
use std::ffi::{CString, c_char, c_void};
use std::time::Instant;

extern "C" {
    fn SDL_GL_GetProcAddress(name: *const c_char) -> *const c_void;
    fn SDL_GL_SetSwapInterval(interval: i32) -> i32;
    fn SDL_GL_SwapWindow(window: *mut c_void);
    fn glGetError() -> u32;
    fn glReadPixels(x: i32, y: i32, width: i32, height: i32, format: u32, kind: u32, data: *mut u8);
    fn glEnable(cap: u32);
    fn glDebugMessageCallback(callback: extern "C" fn(u32, u32, u32, u32, i32, *const c_char, *mut c_void), user: *mut c_void);
}

extern "C" fn debug(_: u32, kind: u32, _: u32, _: u32, _: i32, message: *const c_char, _: *mut c_void) {
    if kind == 0x824c { // GL_DEBUG_TYPE_ERROR
        eprintln!("GL: {}", unsafe { std::ffi::CStr::from_ptr(message) }.to_string_lossy());
    }
}

fn check(stage: &str) -> i32 {
    let error = unsafe { glGetError() };
    if error != 0 { eprintln!("GL error {error} at {stage}"); }
    i32::from(error != 0)
}

#[no_mangle]
pub extern "C" fn engine_probe(window: *mut c_void) -> i32 {
    // The calling SDL probe keeps its context current on this thread.
    unsafe {
        SDL_GL_SetSwapInterval(1);
        glEnable(0x92e0); // GL_DEBUG_OUTPUT
        glEnable(0x8242); // GL_DEBUG_OUTPUT_SYNCHRONOUS
        glDebugMessageCallback(debug, std::ptr::null_mut());
    }
    let mut errors = check("SDL");
    let engine = unsafe {
        Engine::with_context_gl(|name| SDL_GL_GetProcAddress(CString::new(name).unwrap().as_ptr()))
    }.expect("OpenFayth GLES initialization");
    errors += check("engine init");
    let size = [640, 480];
    let scene = InternalTarget::aux_dimensions(&engine, size[0], size[1]);
    let mut post = Post::new_value(&engine, FORMAT);
    errors += check("post init");
    let params = ParametersPost { aspect: 4.0 / 3.0, return_it: true, ..Default::default() };
    let start = Instant::now();
    for frame in 0..120 {
        engine.rule_background([20, frame, 80]);
        engine.image(&scene.view_value, &scene.depth_value, |_| {});
        errors += check("scene");
        post.apply(&engine, &scene, &params, &engine.screen_gl(size), size);
        errors += check("post");
        if frame == 119 {
            let mut pixel = [0u8; 4];
            unsafe { glReadPixels(320, 240, 1, 1, 0x1908, 0x1401, pixel.as_mut_ptr()); }
            println!("Final RGB: {:?}", &pixel[..3]);
            if pixel[..3] != [20, 119, 80] { errors += 1; }
        }
        unsafe { SDL_GL_SwapWindow(window); }
        engine.device.poll(wgpu::Maintain::Poll);
        let error = unsafe { glGetError() };
        if error != 0 {
            eprintln!("GL error {error} on frame {frame}");
            return 1;
        }
    }
    println!("OpenFayth clear + post: 120 swaps in {:.3}s", start.elapsed().as_secs_f64());
    println!("Errors: {errors}");
    i32::from(errors != 0)
}
