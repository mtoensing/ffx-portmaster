#include <SDL2/SDL.h>
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#include <stdio.h>

#ifdef OPENFAYTH
extern int engine_probe(SDL_Window *window);
#endif

int main(void) {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMECONTROLLER | SDL_INIT_AUDIO))
        return fprintf(stderr, "SDL: %s\n", SDL_GetError()), 1;
    printf("SDL video=%s audio=%s\n", SDL_GetCurrentVideoDriver(), SDL_GetCurrentAudioDriver());
    for (int i = 0; i < SDL_NumJoysticks(); ++i) {
        SDL_GameController *pad = SDL_GameControllerOpen(i);
        if (!pad) {
            printf("Unmapped: %s\n", SDL_JoystickNameForIndex(i));
            continue;
        }
        char *mapping = SDL_GameControllerMapping(pad);
        printf("Controller: %s\n", mapping);
        SDL_free(mapping);
        SDL_GameControllerClose(pad);
    }
    SDL_AudioSpec desired = {.freq=48000, .format=AUDIO_S16SYS, .channels=2, .samples=1024};
    SDL_AudioDeviceID audio = SDL_OpenAudioDevice(NULL, 0, &desired, NULL, 0);
    printf("48kHz stereo: %s\n", audio ? "opened" : SDL_GetError());
    if (audio) SDL_CloseAudioDevice(audio);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 0);
    SDL_GL_SetAttribute(SDL_GL_RED_SIZE, 8);
    SDL_GL_SetAttribute(SDL_GL_GREEN_SIZE, 8);
    SDL_GL_SetAttribute(SDL_GL_BLUE_SIZE, 8);
    SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 0);
    SDL_Window *window = SDL_CreateWindow("OpenFayth probe", 0, 0, 640, 480,
        SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN_DESKTOP | SDL_WINDOW_RESIZABLE);
    SDL_GLContext context = window ? SDL_GL_CreateContext(window) : NULL;
    if (!context) return fprintf(stderr, "GLES: %s\n", SDL_GetError()), 1;
    EGLDisplay display = eglGetCurrentDisplay();
    printf("EGL: %s\nEGL extensions: %s\n", eglQueryString(display, EGL_VERSION),
        eglQueryString(display, EGL_EXTENSIONS));
    printf("GLES: %s\nRenderer: %s\nExtensions: %s\n", glGetString(GL_VERSION),
        glGetString(GL_RENDERER), glGetString(GL_EXTENSIONS));
    int width, height;
    SDL_GL_GetDrawableSize(window, &width, &height);
    printf("Drawable: %dx%d\n", width, height);
#ifdef OPENFAYTH
    if (engine_probe(window)) return 1;
#else
    for (int frame = 0; frame < 10; frame++) {
        glClearColor(0.05f, 0.1f, 0.2f, 1);
        glClear(GL_COLOR_BUFFER_BIT);
        SDL_GL_SwapWindow(window);
    }
    GLenum error = glGetError();
    printf("10 swaps, GL error: %u\n", error);
    if (error != GL_NO_ERROR) return 1;
#endif
    SDL_GL_DeleteContext(context);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
