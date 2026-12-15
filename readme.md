


- make
- make run ARGS="arg1 arg2 --flag"
- make lib
- make clean


Вызов из Си:

```bash
make lib && gcc src/test.c build/codegen.o -o build/test
```

Формат файла?

```
StructName
field: u16
text: str
data: buf
```