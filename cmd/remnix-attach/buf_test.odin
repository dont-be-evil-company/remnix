#+build linux, darwin, freebsd, netbsd, openbsd
package main

import "core:testing"

@(test)
test_byte_buf_drain_no_shift_until_compact :: proc(t: ^testing.T) {
	b: Byte_Buf
	defer buf_destroy(&b)
	testing.expect(t, buf_add(&b, {1, 2, 3, 4, 5}))
	buf_drain(&b, 2)
	testing.expect(t, buf_len(&b) == 3)
	s := buf_slice(&b)
	testing.expect(t, len(s) == 3 && s[0] == 3 && s[2] == 5)
	buf_drain(&b, 3)
	testing.expect(t, buf_len(&b) == 0)
}

@(test)
test_tty_read_eof_stops :: proc(t: ^testing.T) {
	testing.expect(t, tty_read_action({.IN}, 0, .NONE, true) == .Stop)
}

@(test)
test_tty_read_hangup_backs_off :: proc(t: ^testing.T) {
	testing.expect(t, tty_read_action({.HUP}, 0, .NONE, false) == .Backoff)
	testing.expect(t, tty_read_action({.ERR}, 0, .NONE, false) == .Backoff)
	testing.expect(t, tty_read_action({.NVAL}, 0, .NONE, false) == .Backoff)
	testing.expect(t, tty_read_action({.IN, .HUP}, 3, .NONE, true) == .Continue)
}

@(test)
test_tty_read_eio_and_eagain_back_off :: proc(t: ^testing.T) {
	testing.expect(t, tty_read_action({.IN}, -1, .EIO, true) == .Backoff)
	testing.expect(t, tty_read_action({.IN}, -1, .EAGAIN, true) == .Backoff)
	testing.expect(t, tty_read_action({.IN}, -1, .EINTR, true) == .Continue)
	testing.expect(t, tty_read_action({.IN}, 4, .NONE, true) == .Continue)
}

@(test)
test_tty_write_eio_backs_off_eagain_waits :: proc(t: ^testing.T) {
	testing.expect(t, tty_write_errno(.EAGAIN) == .Ready)
	testing.expect(t, tty_write_errno(.EWOULDBLOCK) == .Ready)
	testing.expect(t, tty_write_errno(.EIO) == .Backoff)
	testing.expect(t, tty_write_errno(.EPIPE) == .Fatal)
}

@(test)
test_tty_pollout_requires_out :: proc(t: ^testing.T) {
	testing.expect(t, tty_is_writable({.OUT}))
	testing.expect(t, tty_is_writable({.OUT, .ERR}))
	testing.expect(t, tty_is_writable({.OUT, .HUP}))
	testing.expect(t, !tty_is_writable({.ERR}))
	testing.expect(t, !tty_is_writable({.HUP}))
	testing.expect(t, !tty_is_writable({.NVAL}))
	testing.expect(t, !tty_is_writable({}))
}

@(test)
test_byte_buf_cap :: proc(t: ^testing.T) {
	b: Byte_Buf
	defer buf_destroy(&b)
	big := make([]u8, BUF_MAX + 1)
	defer delete(big)
	testing.expect(t, !buf_add(&b, big))
	testing.expect(t, buf_add(&b, {1}))
}
