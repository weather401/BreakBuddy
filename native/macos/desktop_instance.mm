#include "desktop_instance.h"

#include <cerrno>
#include <fcntl.h>
#include <limits.h>
#include <string>
#include <sys/file.h>
#include <unistd.h>

namespace {
int lock_fd = -1;
}

std::int64_t claim_desktop_instance() {
    if (lock_fd >= 0) {
        return 1;
    }

    char directory[PATH_MAX];
    const auto length = confstr(_CS_DARWIN_USER_TEMP_DIR, directory, sizeof(directory));
    if (length == 0 || length > sizeof(directory)) {
        return -1;
    }

    const auto path = std::string(directory) + "/local.idleroom.desktop.lock";
    const int fd = open(path.c_str(), O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0600);
    if (fd < 0) {
        return -1;
    }
    if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
        const int status = errno;
        close(fd);
        return status == EWOULDBLOCK ? 0 : -1;
    }

    lock_fd = fd;
    return 1;
}

void release_desktop_instance() {
    if (lock_fd >= 0) {
        // Keep the lock file so later callers always contend on the same inode.
        close(lock_fd);
        lock_fd = -1;
    }
}
