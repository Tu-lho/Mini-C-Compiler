; ModuleID = 'tests/fibonacci.c'
source_filename = "tests/fibonacci.c"

@fmt = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1

declare i32 @printf(ptr, ...)

declare i32 @atoi(ptr)

define i32 @fibonacci(i32 %0) {
entry:
  %i = alloca i32, align 4
  %temp = alloca i32, align 4
  %b = alloca i32, align 4
  %a = alloca i32, align 4
  %n = alloca i32, align 4
  store i32 %0, ptr %n, align 4
  %n1 = load i32, ptr %n, align 4
  %1 = icmp sle i32 %n1, 0
  br i1 %1, label %then, label %else

then:                                             ; preds = %entry
  ret i32 0

else:                                             ; preds = %entry
  br label %ifcont

ifcont:                                           ; preds = %else
  %n2 = load i32, ptr %n, align 4
  %2 = icmp eq i32 %n2, 1
  br i1 %2, label %then3, label %else4

then3:                                            ; preds = %ifcont
  ret i32 1

else4:                                            ; preds = %ifcont
  br label %ifcont5

ifcont5:                                          ; preds = %else4
  store i32 0, ptr %a, align 4
  store i32 0, ptr %b, align 4
  store i32 0, ptr %temp, align 4
  store i32 0, ptr %i, align 4
  store i32 0, ptr %a, align 4
  store i32 1, ptr %b, align 4
  store i32 2, ptr %i, align 4
  br label %whilecond

whilecond:                                        ; preds = %whilebody, %ifcont5
  %i6 = load i32, ptr %i, align 4
  %n7 = load i32, ptr %n, align 4
  %3 = icmp sle i32 %i6, %n7
  br i1 %3, label %whilebody, label %whileend

whilebody:                                        ; preds = %whilecond
  %a8 = load i32, ptr %a, align 4
  %b9 = load i32, ptr %b, align 4
  %4 = add i32 %a8, %b9
  store i32 %4, ptr %temp, align 4
  %b10 = load i32, ptr %b, align 4
  store i32 %b10, ptr %a, align 4
  %temp11 = load i32, ptr %temp, align 4
  store i32 %temp11, ptr %b, align 4
  %i12 = load i32, ptr %i, align 4
  %5 = add i32 %i12, 1
  store i32 %5, ptr %i, align 4
  br label %whilecond

whileend:                                         ; preds = %whilecond
  %b13 = load i32, ptr %b, align 4
  ret i32 %b13
}

define i32 @main(i32 %argc, ptr %argv) {
entry:
  %result = alloca i32, align 4
  %n = alloca i32, align 4
  store i32 0, ptr %n, align 4
  %argvptr = getelementptr ptr, ptr %argv, i32 1
  %argvload = load ptr, ptr %argvptr, align 8
  %atoitmp = call i32 @atoi(ptr %argvload)
  store i32 %atoitmp, ptr %n, align 4
  store i32 0, ptr %result, align 4
  %n1 = load i32, ptr %n, align 4
  %calltmp = call i32 @fibonacci(i32 %n1)
  store i32 %calltmp, ptr %result, align 4
  %result2 = load i32, ptr %result, align 4
  %printfcall = call i32 (ptr, ...) @printf(ptr @fmt, i32 %result2)
  ret i32 0
}
