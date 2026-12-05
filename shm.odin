package main

import "core:sys/posix"

randname :: proc(buf: []u8) {
	assert(len(buf) >= 6)

	ts: posix.timespec
	_ = posix.clock_gettime(posix.CLOCK_REALTIME, &ts)

	r := i64(ts.tv_nsec)
	for i in 0..<6 {
		buf[i] = u8('A' + (r & 15) + (r & 16) * 2)
		r >>= 5
	}
}

create_shm_file :: proc() -> posix.fd_t {
	for retries := 100; retries > 0; retries -= 1 {
		// "/wl_shm-" + six generated characters + NUL
		name: [15]u8 = { '/', 'w', 'l', '_', 's', 'h', 'm', '-', 'X', 'X', 'X', 'X', 'X', 'X', 0 }
		randname(name[8:14])

		fd := posix.shm_open(
			cstring(&name[0]),
			posix.O_RDWR | posix.O_CREAT | posix.O_EXCL,
			0o600,
		)
		if fd >= 0 {
			_ = posix.shm_unlink(cstring(&name[0]))
			return fd
		}

		if posix.errno() != posix.EEXIST {
			break
		}
	}
	return -1
}

allocate_shm_file :: proc(size: posix.off_t) -> posix.fd_t {
	fd := create_shm_file()
	if fd < 0 {
		return -1
	}

	for {
		if posix.ftruncate(fd, size) == 0 {
			return fd
		}
		if posix.errno() != posix.EINTR {
			_ = posix.close(fd)
			return -1
		}
	}
}
