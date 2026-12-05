package main

import "core:sys/posix"

randname :: proc "c" (buf: []u8) {
	assert_contextless(len(buf) >= 6)

	ts: posix.timespec
	_ = posix.clock_gettime(.REALTIME, &ts)

	r := i64(ts.tv_nsec)
	for i in 0..<6 {
		buf[i] = u8('A' + (r & 15) + (r & 16) * 2)
		r >>= 5
	}
}

create_shm_file :: proc "c" () -> posix.FD {
	for retries := 100; retries > 0; retries -= 1 {
		// "/wl_shm-" + six generated characters + NUL
		name: [15]u8 = { '/', 'w', 'l', '_', 's', 'h', 'm', '-', 'X', 'X', 'X', 'X', 'X', 'X', 0 }
		randname(name[8:14])

		fd := posix.shm_open(
			cstring(&name[0]),
			posix.O_Flags{.RDWR, .CREAT, .EXCL},
			posix.mode_t{.IRUSR, .IWUSR},
		)
		if fd >= 0 {
			_ = posix.shm_unlink(cstring(&name[0]))
			return fd
		}

		if posix.errno() != .EEXIST {
			break
		}
	}
	return -1
}

allocate_shm_file :: proc "c" (size: posix.off_t) -> posix.FD {
	fd := create_shm_file()
	if fd < 0 {
		return -1
	}

	for {
		if posix.ftruncate(fd, size) == .OK {
			return fd
		}
		if posix.errno() != .EINTR {
			_ = posix.close(fd)
			return -1
		}
	}
}
