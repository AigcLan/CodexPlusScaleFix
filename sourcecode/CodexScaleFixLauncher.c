#include <limits.h>
#include <mach-o/dyld.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv) {
    (void)argc;
    (void)argv;

    char executable_path[PATH_MAX];
    uint32_t size = sizeof(executable_path);
    if (_NSGetExecutablePath(executable_path, &size) != 0) {
        return 1;
    }

    char resolved_path[PATH_MAX];
    if (realpath(executable_path, resolved_path) == NULL) {
        return 1;
    }

    const char *needle = "/Contents/MacOS/";
    char *bundle_suffix = strstr(resolved_path, needle);
    if (bundle_suffix == NULL) {
        return 1;
    }

    char script_path[PATH_MAX];
    size_t bundle_len = (size_t)(bundle_suffix - resolved_path);
    const char *script_suffix = "/Contents/Resources/launcher.sh";
    if (bundle_len + strlen(script_suffix) + 1 > sizeof(script_path)) {
        return 1;
    }

    memcpy(script_path, resolved_path, bundle_len);
    script_path[bundle_len] = '\0';
    strcat(script_path, script_suffix);

    pid_t pid = fork();
    if (pid == 0) {
        setsid();
        execl("/bin/zsh", "zsh", script_path, (char *)NULL);
        _exit(127);
    }

    return pid < 0 ? 1 : 0;
}
