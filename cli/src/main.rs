#![no_std]
#![no_main]

use core::{
    arch::{asm, naked_asm},
    panic::PanicInfo,
};

use lib::*;
use sys_call::*;

const STDOUT: usize = 1;
const STDERR: usize = 2;

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
    unsafe { asm!("mov rax, 60", "mov rdi, 1", "syscall", options(noreturn)) }
}

#[unsafe(no_mangle)]
#[unsafe(naked)]
pub extern "C" fn _start() -> ! {
    naked_asm!(
        "mov rdi, [rsp]",
        "lea rsi, [rsp + 8]",
        "and rsp, -16",
        "call {main}",
        main = sym main
    );
}
extern "C" fn main(argc: isize, argv: *const *const u8) -> ! {
    let out = unsafe { parse_args(argc, argv) };
    if out.code != 0 {
        let err_str = match out.code {
            1 => "too few arguments\n",
            2 => "unknown argument\n",
            4 => "missing value after -i/-o\n",
            _ => "parse_args: unknown error code\n",
        };
        write(STDERR, err_str.as_bytes());
        exit(1)
    }

    if out.result.is_null() {
        write(STDERR, b"parse_args returns nul\n");
        exit(1)
    }

    let args = unsafe {
        match out.result.as_ref() {
            Some(x) => x,
            None => {
                write(STDERR, b"args cast failed\n");
                exit(1)
            }
        }
    };

    if args.input_path.is_null() {
        write(STDERR, b"input file is missing\n");
        exit(1)
    }
    if args.output_path.is_null() {
        write(STDERR, b"output file is missing\n");
        exit(1)
    }

    if (args.langs as u8) == 0u8 {
        write(STDOUT, b"nothing to do\n");
        exit(0)
    }

    // По идеи если вызвать sys_brk с этим адресом,
    // то мы полностью отчищаем:
    // input file
    // parser
    // output file
    let (data, code) = unsafe {
        let r = read_file(args.input_path);
        // (rax:rdx)
        (r as u64 as *const u8, (r >> 64) as u64)
    };

    if code != 0 {
        let err_str = match code {
            1 => "failed to open file\n",
            2 => "sys_brk failed\n",
            3 => "failed to read file\n",
            _ => "unknown error code\n",
        };
        write(STDERR, b"input file error: ");
        write(STDERR, err_str.as_bytes());
        exit(1)
    }

    let parser = unsafe {
        match parse_data(data).as_ref() {
            Some(x) => x,
            None => {
                write(STDERR, b"parser cast failed\n");
                exit(1)
            }
        }
    };

    if parser.err_code != 0 {
        let err_str = match parser.err_code {
            1 => "sys_brk failed\n",
            2 => "tag not found\n",
            3 => "invalid syntaxis: \':\' or \',\' is missing\n",
            4 => "invalid type\n",
            _ => "unknown error code\n",
        };

        write(STDERR, b"parser: ");
        write(STDERR, err_str.as_bytes());
        exit(1)
    }

    // write_n(STDOUT, parser.tag, parser.tag_len as usize);
    // write(STDOUT, b"\n");

    // let mut i = 0;
    // let fields_len = parser.fields.len;
    // while i < fields_len {
    //     unsafe {
    //         let field_ptr: *const FieldItem = parser
    //             .fields
    //             .ptr
    //             .wrapping_add(i.wrapping_mul(size_of::<FieldItem>()))
    //             as _;
    //         let field = match field_ptr.as_ref() {
    //             Some(x) => x,
    //             None => {
    //                 write(STDERR, b"field item cast failed\n");
    //                 exit(1)
    //             }
    //         };
    //         write_n(STDOUT, field.name, field.len);
    //         write(STDOUT, b"\n");
    //         i = i.wrapping_add(1);
    //     }
    // }

    if args.langs.contains(LangFlags::H) {
        let err_code = unsafe { write_output_h(args.output_path, parser) };
        if err_code != 0 {
            let err_str = match err_code {
                1 => "failed to open file\n",
                _ => "unknown error code\n",
            };
            write(STDERR, b"write_output_h error: ");
            write(STDERR, err_str.as_bytes());
            exit(1)
        }
    }

    if args.langs.contains(LangFlags::C) {
        let err_code = unsafe { write_output_c(args.output_path, parser) };
        if err_code != 0 {
            let err_str = match err_code {
                1 => "failed to open file\n",
                _ => "unknown error code\n",
            };
            write(STDERR, b"write_output_c error: ");
            write(STDERR, err_str.as_bytes());
            exit(1)
        }
    }

    write(STDOUT, b"done\n");
    exit(0);
}

mod lib {
    use core::u128;

    // Args

    #[repr(C)]
    pub struct ParseArgsResult {
        // System V ABI
        pub result: *const Args, // RAX
        pub code: usize,         // RDX
    }

    #[repr(C)]
    pub struct Args {
        // Allocated in bss section
        pub langs: LangFlags,
        _pad: [u8; 7],
        pub input_path: *const u8,
        pub output_path: *const u8,
    }

    #[repr(u8)]
    #[derive(Clone, Copy, PartialEq, Eq)]
    pub enum LangFlags {
        NONE = 0u8,
        C = 1u8 << 0,
        H = 1u8 << 1,
        RS = 1u8 << 2,
    }

    impl LangFlags {
        pub fn contains(&self, flag: LangFlags) -> bool {
            let mask = flag as u8;
            ((*self as u8) & mask) == mask
        }
    }

    // Parser

    #[repr(C)]
    pub struct DataParser {
        pub tag: *const u8, // brk_ptr_start
        pub fields: FieldsBuf,
        pub tag_len: u32,
        _reading_tag_flag: u8, // unused
        pub err_code: u8,
    }

    #[repr(C)]
    pub struct FieldsBuf {
        pub ptr: *const u8,
        pub len: usize,
    }

    #[repr(C, packed)]
    pub struct FieldItem {
        pub name: *const u8,
        pub len: usize,
        pub r#type: u8,
    }

    #[link(name = "codegen", kind = "static")]
    unsafe extern "C" {
        pub unsafe fn parse_args(argc: isize, argv: *const *const u8) -> ParseArgsResult;
        pub unsafe fn read_file(filename: *const u8) -> u128; // RDX:RAX
        pub unsafe fn str_null_index(str: *const u8) -> usize;
        pub unsafe fn parse_data(data: *const u8) -> *const DataParser;
        pub unsafe fn free_data_parser();

        pub unsafe fn write_output_h(filename: *const u8, parser: *const DataParser) -> usize;
        pub unsafe fn write_output_c(filename: *const u8, parser: *const DataParser) -> usize;
    }
}

mod sys_call {
    use core::arch::asm;

    pub fn write(fd: usize, buf: &[u8]) {
        unsafe {
            asm!(
                "syscall",
                in("rax") 1,
                in("rdi") fd,
                in("rsi") buf.as_ptr(),
                in("rdx") buf.len(),
                out("rcx") _,
                out("r11") _,
                options(nostack, preserves_flags)
            );
        }
    }

    pub fn write_n(fd: usize, buf: *const u8, len: usize) {
        unsafe {
            asm!(
                "syscall",
                in("rax") 1,
                in("rdi") fd,
                in("rsi") buf,
                in("rdx") len,
                out("rcx") _,
                out("r11") _,
                options(nostack, preserves_flags)
            );
        }
    }

    pub fn exit(code: i32) -> ! {
        unsafe {
            asm!(
                "mov rax, 60",
                "syscall",
                in("rdi") code,
                options(noreturn)
            );
        }
    }
}
