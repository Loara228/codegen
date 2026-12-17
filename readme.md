


- make
- make run ARGS="arg1 arg2 --flag"
- make lib
- make clean

че дальше
- динамический массив с кодом типа данных.
- parse input
- output

Вызов из Си:

```bash
make lib && gcc src/test.c build/codegen.o -o build/test
```

Формат файла?

```
@StructName@
    field:u16,
    text:str,
    data:buf,
```

parse_tag(char*, start_index) -> end_index
- найти @
- найти пробел или \n
- сохранить tag
- flag = reading_struct