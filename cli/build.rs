fn main() {
    println!("cargo:rerun-if-changed=../lib");
    
    nasm_rs::Build::new()
        .file("../lib/codegen.asm")
        .include("../lib/")
        .flag("-g")
        .flag("-Fdwarf")
        .compile("codegen")
        .expect("Failed to compile NASM");
}