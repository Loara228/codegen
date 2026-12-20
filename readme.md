
# codegen

йоу

todo:

- [x] создание дескриптора отдельным файлом. Передача его в RDX, далее просто `mov r8, rdx`
- [ ] write_output_X больше не юзает входной RDI
- [ ] .rs
- [ ] разные файлы

## Формат файла

```
@StructName@
    field:      u16,
    title:      str,
    buffuer:    data
```

`❯ cargo run -- -i "example.txt" -o "c_output.c" --rs --c`