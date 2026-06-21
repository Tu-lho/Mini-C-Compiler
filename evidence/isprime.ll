; ModuleID = 'tests/isprime.c'
source_filename = "tests/isprime.c"

@fmt = private unnamed_addr constant [6 x i8] c"true\0A\00", align 1
@fmt.1 = private unnamed_addr constant [7 x i8] c"false\0A\00", align 1

declare i32 @printf(ptr, ...)

declare i32 @atoi(ptr)

define i32 @isPrime(i32 %0) {
entry:
  %i = alloca i32, align 4
  %n = alloca i32, align 4
  store i32 %0, ptr %n, align 4
  %n1 = load i32, ptr %n, align 4
  %1 = icmp slt i32 %n1, 2
  br i1 %1, label %then, label %else

then:                                             ; preds = %entry
  ret i32 0

else:                                             ; preds = %entry
  br label %ifcont

ifcont:                                           ; preds = %else
  %n2 = load i32, ptr %n, align 4
  %2 = icmp eq i32 %n2, 2
  br i1 %2, label %then3, label %else4

then3:                                            ; preds = %ifcont
  ret i32 1

else4:                                            ; preds = %ifcont
  br label %ifcont5

ifcont5:                                          ; preds = %else4
  %n6 = load i32, ptr %n, align 4
  %3 = srem i32 %n6, 2
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %then7, label %else8

then7:                                            ; preds = %ifcont5
  ret i32 0

else8:                                            ; preds = %ifcont5
  br label %ifcont9

ifcont9:                                          ; preds = %else8
  store i32 0, ptr %i, align 4
  store i32 3, ptr %i, align 4
  br label %whilecond

whilecond:                                        ; preds = %ifcont17, %ifcont9
  %i10 = load i32, ptr %i, align 4
  %i11 = load i32, ptr %i, align 4
  %5 = mul i32 %i10, %i11
  %n12 = load i32, ptr %n, align 4
  %6 = icmp sle i32 %5, %n12
  br i1 %6, label %whilebody, label %whileend

whilebody:                                        ; preds = %whilecond
  %n13 = load i32, ptr %n, align 4
  %i14 = load i32, ptr %i, align 4
  %7 = srem i32 %n13, %i14
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %then15, label %else16

whileend:                                         ; preds = %whilecond
  ret i32 1

then15:                                           ; preds = %whilebody
  ret i32 0

else16:                                           ; preds = %whilebody
  br label %ifcont17

ifcont17:                                         ; preds = %else16
  %i18 = load i32, ptr %i, align 4
  %9 = add i32 %i18, 2
  store i32 %9, ptr %i, align 4
  br label %whilecond
}

define i32 @main(i32 %argc, ptr %argv) {
entry:
  %n = alloca i32, align 4
  store i32 0, ptr %n, align 4
  %argvptr = getelementptr ptr, ptr %argv, i32 1
  %argvload = load ptr, ptr %argvptr, align 8
  %atoitmp = call i32 @atoi(ptr %argvload)
  store i32 %atoitmp, ptr %n, align 4
  %n1 = load i32, ptr %n, align 4
  %calltmp = call i32 @isPrime(i32 %n1)
  %ifcond = icmp ne i32 %calltmp, 0
  br i1 %ifcond, label %then, label %else

then:                                             ; preds = %entry
  %printfcall = call i32 (ptr, ...) @printf(ptr @fmt)
  br label %ifcont

else:                                             ; preds = %entry
  %printfcall2 = call i32 (ptr, ...) @printf(ptr @fmt.1)
  br label %ifcont

ifcont:                                           ; preds = %else, %then
  ret i32 0
}
