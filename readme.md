
# codegen

Простенький кодогенератор для другого проекта.
Работает только на Linux x86-64. Проект делится на две части. Первая - основа проекта, где происходит основная работа. Вторая - CLI для взаимодействия.


Не думаю что захочу дальше тут копаться, но в случае чего task list:

- Сделать обработку расширения выходным файлам и сделать разные выходные файлы
- Добавить в rs файл использование `models::*`, `models::utils::*` ну и всякое такое.
- В конструкторе Rust структуры добавить `Vec<u8>`

## Размер сборки

- Debug: 38,696 bytes.
- Release: 11,528 bytes.

## Input

Для входных данных используется отдельный файл с определенным синтаксимом.

Пример файла _example.txt_ со всеми типами данных:

```txt
@ExampleStruct@
    field1:     u8,
    field2:     u16,
    field3:     u32,
    field4:     u64,
    field5:     i8,
    field6:     i16,
    field7:     i32,
    field8:     i64,
    field9:     f32,
    field10:    f64,
    text1:      str,
    text2:      str,
    buffer1:    data,
    buffer2:    data,
```

## Компиляция

```bash
# Для компиляции требуется NASM и Cargo
nasm --version && cargo --version
cargo build --release
```

## Использование


```bash
codegen-cli
A lightweight code generator.

USAGE:
    codegen-cli -i <FILE1> -o <FILE2> [OPTIONS]

REQUIRED:
    -i <FILE1>      Path to the input file
    -o <FILE2>      Path to the output file

OPTIONS:
    --c             Generate .c file
    --h             Generate .h file
    --rs            Generate .rs file

    -h
    -help
```

## Output

Пример вывода со всеми типами данных:

### --rs

```rs
// RS (raw) SECTION:
use std::{ffi::{CStr, c_char, c_int}, ptr};

#[derive(Default)]
#[repr(C)]
pub struct RawExampleStructPacket {
	pub field1: u8,
	pub field2: u16,
	pub field3: u32,
	pub field4: u64,
	pub field5: i8,
	pub field6: i16,
	pub field7: i32,
	pub field8: i64,
	pub field9: f32,
	pub field10: f64,
	pub text1: *const c_char,
	pub text2: *const c_char,
	pub buffer1: *const u8,
	pub buffer2: *const u8,
}

unsafe extern "C" {
	pub unsafe fn ser_examplestruct_packet(pk: *const RawExampleStructPacket, out_size: *mut usize) -> *const u8;
	pub unsafe fn free_examplestruct_packet(pk: *mut RawExampleStructPacket);
	pub unsafe fn de_examplestruct_packet(data: *const u8, size: usize, pk: *mut RawExampleStructPacket) -> c_int;
}
// RS SECTION:
#[derive(Debug)]
pub struct ExampleStructPacket {
	pub field1: u8,
	pub field2: u16,
	pub field3: u32,
	pub field4: u64,
	pub field5: i8,
	pub field6: i16,
	pub field7: i32,
	pub field8: i64,
	pub field9: f32,
	pub field10: f64,
	pub text1: CString,
	pub text2: CString,
	pub buffer1: Vec<u8>,
	pub buffer2: Vec<u8>,
}

impl ExampleStructPacket {
	pub fn new(field1: u8, field2: u16, field3: u32, field4: u64, field5: i8, field6: i16, field7: i32, field8: i64, field9: f32, field10: f64, text1: &str, text2: &str, buffer1: *const u8, buffer2: *const u8) -> Self {
		Self {
			field1: field1,
			field2: field2,
			field3: field3,
			field4: field4,
			field5: field5,
			field6: field6,
			field7: field7,
			field8: field8,
			field9: field9,
			field10: field10,
			text1: to_cstring(text1),
			text2: to_cstring(text2),
			buffer1: copy_c_buffer_unchecked(buffer1),
			buffer2: copy_c_buffer_unchecked(buffer2),
		}
	}
}

#[cfg(feature = "binary-formatter")]
impl From<&ExampleStructPacket> for RawExampleStructPacket {
	fn from(value: &ExampleStructPacket) -> Self {
		RawExampleStructPacket {
			field1: value.field1,
			field2: value.field2,
			field3: value.field3,
			field4: value.field4,
			field5: value.field5,
			field6: value.field6,
			field7: value.field7,
			field8: value.field8,
			field9: value.field9,
			field10: value.field10,
			text1: value.text1.as_ptr(),
			text2: value.text2.as_ptr(),
			buffer1: value.buffer1.as_ptr(),
			buffer2: value.buffer2.as_ptr(),
		}
	}
}

#[cfg(feature = "binary-formatter")]
impl Packet for ExampleStructPacket {
	type Raw = RawExampleStructPacket;

	const TAG: &str = "ExampleStructPacket";

	const SER_FUNC: unsafe extern "C" fn(*const RawExampleStructPacket, *mut usize) -> *const u8 =
		ser_examplestruct_packet;
	const DE_FUNC: unsafe extern "C" fn(*const u8, usize, *mut RawExampleStructPacket) -> c_int =
		de_examplestruct_packet;
	const FREE_FUNC: unsafe extern "C" fn(*mut RawExampleStructPacket) = free_examplestruct_packet;

	unsafe fn from_raw(raw: &Self::Raw) -> Option<Self> {
		if raw.text1.is_null() {
			return None;
		}
		if raw.text2.is_null() {
			return None;
		}
		if raw.buffer1.is_null() {
			return None;
		}
		if raw.buffer2.is_null() {
			return None;
		}
		let field1 = raw.field1;
		let field2 = raw.field2;
		let field3 = raw.field3;
		let field4 = raw.field4;
		let field5 = raw.field5;
		let field6 = raw.field6;
		let field7 = raw.field7;
		let field8 = raw.field8;
		let field9 = raw.field9;
		let field10 = raw.field10;
		let text1 = unsafe { CStr::from_ptr(raw.text1) }.to_owned();
		let text2 = unsafe { CStr::from_ptr(raw.text2) }.to_owned();
		let buffer1 = copy_c_buffer_unchecked(raw.buffer1);
		let buffer2 = copy_c_buffer_unchecked(raw.buffer2);
		Some(Self {
			field1,
			field2,
			field3,
			field4,
			field5,
			field6,
			field7,
			field8,
			field9,
			field10,
			text1,
			text2,
			buffer1,
			buffer2,
		})
	}
}
```

### --h

```h
// H SECTION:
#pragma once

#include <stdint.h>
#include <stddef.h>

#define EXAMPLESTRUCT_PACKET_TAG "ExampleStructPacket"
typedef struct {
	uint8_t field1;
	uint16_t field2;
	uint32_t field3;
	uint64_t field4;
	int8_t field5;
	int16_t field6;
	int32_t field7;
	int64_t field8;
	float field9;
	double field10;
	char* text1;
	char* text2;
	char* buffer1;
	char* buffer2;
	
} ExampleStructPacket;

#ifdef __cplusplus
extern "C" {
#endif

unsigned char *ser_examplestruct_packet(const ExampleStructPacket *pk, size_t *out_size);
void free_examplestruct_packet(ExampleStructPacket *pk);
int de_examplestruct_packet(const unsigned char *data, size_t len, ExampleStructPacket *pk);

#ifdef __cplusplus
}
#endif
```

### --c

```c
// C SECTION:
#include "binary_formatter.h"

unsigned char *ser_examplestruct_packet(const ExampleStructPacket *pk, size_t *out_size)
{
	if (out_size == NULL)
		return NULL;
	*out_size = 0;
	if (pk == NULL)
		return NULL;

	Writer w = writer_new();
	w_tag(&w, EXAMPLESTRUCT_PACKET_TAG);
	w_u8(&w, pk->field1);
	w_u16(&w, pk->field2);
	w_u32(&w, pk->field3);
	w_u64(&w, pk->field4);
	w_i8(&w, pk->field5);
	w_i16(&w, pk->field6);
	w_i32(&w, pk->field7);
	w_i64(&w, pk->field8);
	w_f32(&w, pk->field9);
	w_f64(&w, pk->field10);
	w_str(&w, pk->text1);
	w_str(&w, pk->text2);
	w_data(&w, pk->buffer1);
	w_data(&w, pk->buffer2);
	

	if (r.error || r.pos != r.size)
	{
		free_examplestruct_packet(pk);
		return -1;
	}
	return 0;
}
void free_examplestruct_packet(ExampleStructPacket *pk)
{
	if (pk == NULL)
		return;
	free(pk->text1);
	pk->text1 = NULL;
	free(pk->text2);
	pk->text2 = NULL;
	free(pk->buffer1);
	pk->buffer1 = NULL;
	free(pk->buffer2);
	pk->buffer2 = NULL;
}

int de_examplestruct_packet(const unsigned char *data, size_t len, ExampleStructPacket *pk)
{
	if (pk == NULL)
		return -1;
	memset(pk, 0, sizeof *pk);
	if (data == NULL)
		return -1;

	Reader r = reader_new(data, len);
	r_tag(&r, EXAMPLESTRUCT_TAG);
	r_u8(&r, &pk->field1);
	r_u16(&r, &pk->field2);
	r_u32(&r, &pk->field3);
	r_u64(&r, &pk->field4);
	r_i8(&r, &pk->field5);
	r_i16(&r, &pk->field6);
	r_i32(&r, &pk->field7);
	r_i64(&r, &pk->field8);
	r_f32(&r, &pk->field9);
	r_f64(&r, &pk->field10);
	r_str(&r, &pk->text1);
	r_str(&r, &pk->text2);
	r_data(&r, &pk->buffer1);
	r_data(&r, &pk->buffer2);
	

	if (r.error || r.pos != r.size)
	{
		free_examplestruct_packet(pk);
		return -1;
	}
	return 0;
}
```
