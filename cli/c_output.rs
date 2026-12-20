
// RS (raw) SECTION:
use std::{ffi::{CStr, c_char, c_int}, ptr};

#[derive(Default)]
#[repr(C)]
pub struct RawStructNamePacket {
	pub field1: u8,
	pub field2: i64,
	pub field3: f32,
	pub text: *const c_char,
	pub buffer: *const u8,
}

unsafe extern "C" {
	pub unsafe fn ser_structname_packet(pk: *const RawStructNamePacket, out_size: *mut usize) -> *const u8;
	pub unsafe fn free_structname_packet(pk: *mut RawStructNamePacket);
	pub unsafe fn de_structname_packet(data: *const u8, size: usize, pk: *mut RawStructNameacket) -> c_int;
}
// RS SECTION:
#[derive(Debug)]
pub struct StructNamePacket {
	pub field1: u8,
	pub field2: i64,
	pub field3: f32,
	pub text: CString,
	pub buffer: *const u8,
}

impl StructName