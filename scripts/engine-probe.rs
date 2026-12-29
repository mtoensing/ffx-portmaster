#![no_main]

use ffx_engine::{Engine, FORMAT, interface::{ElementInterface, Interface}, post::{InternalTarget, ParametersPost, Post}};
use std::ffi::{CString, c_char, c_void};
use std::io::Write;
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

fn capture() {
    let mut pixels = vec![0u8; 640 * 480 * 4];
    unsafe { glReadPixels(0, 0, 640, 480, 0x1908, 0x1401, pixels.as_mut_ptr()); }
    let mut file = std::io::BufWriter::new(std::fs::File::create("probe.ppm").unwrap());
    file.write_all(b"P6\n640 480\n255\n").unwrap();
    for row in pixels.chunks_exact(640 * 4).rev() {
        for pixel in row.chunks_exact(4) { file.write_all(&pixel[..3]).unwrap(); }
    }
}

fn benchmark(engine: &Engine, window: *mut c_void) -> i32 {
    let output = [640, 480];
    let mut post = Post::new_value(engine, FORMAT);
    let mut ui = Interface::new_data(engine);
    let params = ParametersPost { aspect: 4.0 / 3.0, return_it: true, ..Default::default() };
    let mut errors = 0;
    let sizes = [[640, 480], [512, 384], [480, 360], [400, 300], [320, 240]];
    let count = if std::env::var_os("FFX_PROBE_SINGLE").is_some() { 1 } else { sizes.len() };
    for &[width, height] in &sizes[..count] {
        let scene = InternalTarget::aux_dimensions(engine, width, height);
        let mut times = Vec::with_capacity(300);
        let mut swap_ms = 0.;
        for frame in 0..330 {
            let start = Instant::now();
            let mut quads = Vec::with_capacity(64);
            for index in 0..64 {
                let x = ((index % 8) * 64) as f32;
                let y = ((index / 8) * 52) as f32;
                let color = [(index * 4) as u8, (frame % 256) as u8, (255 - index * 4) as u8, 128];
                quads.push(ElementInterface::flat_area([x + 2., y + 2., x + 62., y + 50.], [color; 4]));
            }
            ui.prepare(engine, &quads);
            engine.image(&scene.view_value, &scene.depth_value, |pass| { ui.draw_value(pass); });
            post.apply(engine, &scene, &params, &engine.screen_gl(output), output);
            if frame == 0 && width == 640 { capture(); }
            let swap = Instant::now();
            unsafe { SDL_GL_SwapWindow(window); }
            if frame >= 30 { swap_ms += swap.elapsed().as_secs_f64() * 1000.; }
            engine.device.poll(wgpu::Maintain::Poll);
            errors += check("UI pass");
            if frame >= 30 { times.push(start.elapsed().as_secs_f64() * 1000.); }
        }
        times.sort_by(f64::total_cmp);
        let mean = times.iter().sum::<f64>() / times.len() as f64;
        let low = 1000. * 3. / times[297..].iter().sum::<f64>();
        println!("UI {width}x{height} swaps=300 fps={:.2} mean_ms={mean:.2} swap_ms={:.2} p99_ms={:.2} low1={low:.2} max_ms={:.2} errors={errors}",
            1000. / mean, swap_ms / 300., times[296], times[299]);
    }
    i32::from(errors != 0)
}

#[no_mangle]
pub extern "C" fn engine_probe(window: *mut c_void) -> i32 {
    // The calling SDL probe keeps its context current on this thread.
    unsafe {
        let interval = if std::env::var_os("FFX_PROBE_UNSYNCED").is_some() { 0 } else { 1 };
        println!("Swap interval {interval}, SDL result {}", SDL_GL_SetSwapInterval(interval));
        glEnable(0x92e0); // GL_DEBUG_OUTPUT
        glEnable(0x8242); // GL_DEBUG_OUTPUT_SYNCHRONOUS
        glDebugMessageCallback(debug, std::ptr::null_mut());
    }
    let mut errors = check("SDL");
    let engine = unsafe {
        Engine::with_context_gl(|name| SDL_GL_GetProcAddress(CString::new(name).unwrap().as_ptr()))
    }.expect("OpenFayth GLES initialization");
    errors += check("engine init");
    if std::env::var_os("FFX_PROBE_UI").is_some() {
        return benchmark(&engine, window) | i32::from(errors != 0);
    }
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
