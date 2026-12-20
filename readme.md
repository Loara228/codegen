
# codegen

йоу

todo:

- создание дескриптора отдельным файлом. Передача его в RDX, далее просто `mov r8, rdx`

## Формат файла

```
@StructName@
    field:      u16,
    title:      str,
    buffuer:    data

```

`❯ cargo run -- -i "example.txt" -o "c_output.c" --rs --c`