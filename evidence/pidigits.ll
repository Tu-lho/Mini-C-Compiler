; ModuleID = 'tests/pidigits.c'
source_filename = "tests/pidigits.c"

@fmt = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@fmt.1 = private unnamed_addr constant [2 x i8] c"0\00", align 1
@fmt.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@fmt.3 = private unnamed_addr constant [2 x i8] c"9\00", align 1
@fmt.4 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@fmt.5 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1

declare i32 @printf(ptr, ...)

declare i32 @atoi(ptr)

define i32 @main(i32 %argc, ptr %argv) {
entry:
  %x = alloca i32, align 4
  %q = alloca i32, align 4
  %j = alloca i32, align 4
  %first = alloca i32, align 4
  %predigit = alloca i32, align 4
  %nines = alloca i32, align 4
  %i = alloca i32, align 4
  %a = alloca [5000 x i32], align 4
  %len = alloca i32, align 4
  %n = alloca i32, align 4
  store i32 0, ptr %n, align 4
  %argvptr = getelementptr ptr, ptr %argv, i32 1
  %argvload = load ptr, ptr %argvptr, align 8
  %atoitmp = call i32 @atoi(ptr %argvload)
  store i32 %atoitmp, ptr %n, align 4
  %n1 = load i32, ptr %n, align 4
  %0 = icmp sle i32 %n1, 0
  br i1 %0, label %then, label %else

then:                                             ; preds = %entry
  %printfcall = call i32 (ptr, ...) @printf(ptr @fmt)
  ret i32 0

else:                                             ; preds = %entry
  br label %ifcont

ifcont:                                           ; preds = %else
  store i32 0, ptr %len, align 4
  %n2 = load i32, ptr %n, align 4
  %1 = mul i32 %n2, 10
  %2 = sdiv i32 %1, 3
  %3 = add i32 %2, 1
  store i32 %3, ptr %len, align 4
  store i32 0, ptr %i, align 4
  store i32 0, ptr %i, align 4
  br label %whilecond

whilecond:                                        ; preds = %whilebody, %ifcont
  %i3 = load i32, ptr %i, align 4
  %len4 = load i32, ptr %len, align 4
  %4 = icmp slt i32 %i3, %len4
  br i1 %4, label %whilebody, label %whileend

whilebody:                                        ; preds = %whilecond
  %i5 = load i32, ptr %i, align 4
  %a_elem = getelementptr [5000 x i32], ptr %a, i32 0, i32 %i5
  store i32 2, ptr %a_elem, align 4
  %i6 = load i32, ptr %i, align 4
  %5 = add i32 %i6, 1
  store i32 %5, ptr %i, align 4
  br label %whilecond

whileend:                                         ; preds = %whilecond
  store i32 0, ptr %nines, align 4
  store i32 0, ptr %predigit, align 4
  store i32 0, ptr %first, align 4
  store i32 0, ptr %nines, align 4
  store i32 0, ptr %predigit, align 4
  store i32 1, ptr %first, align 4
  store i32 0, ptr %j, align 4
  store i32 0, ptr %j, align 4
  br label %whilecond7

whilecond7:                                       ; preds = %ifcont59, %whileend
  %j10 = load i32, ptr %j, align 4
  %n11 = load i32, ptr %n, align 4
  %6 = icmp slt i32 %j10, %n11
  br i1 %6, label %whilebody8, label %whileend9

whilebody8:                                       ; preds = %whilecond7
  store i32 0, ptr %q, align 4
  store i32 0, ptr %q, align 4
  %len12 = load i32, ptr %len, align 4
  %7 = sub i32 %len12, 1
  store i32 %7, ptr %i, align 4
  br label %whilecond13

whileend9:                                        ; preds = %whilecond7
  %predigit61 = load i32, ptr %predigit, align 4
  %printfcall62 = call i32 (ptr, ...) @printf(ptr @fmt.4, i32 %predigit61)
  %printfcall63 = call i32 (ptr, ...) @printf(ptr @fmt.5)
  ret i32 0

whilecond13:                                      ; preds = %whilebody14, %whilebody8
  %i16 = load i32, ptr %i, align 4
  %8 = icmp sge i32 %i16, 0
  br i1 %8, label %whilebody14, label %whileend15

whilebody14:                                      ; preds = %whilecond13
  store i32 0, ptr %x, align 4
  %i17 = load i32, ptr %i, align 4
  %a_elem18 = getelementptr [5000 x i32], ptr %a, i32 0, i32 %i17
  %a_val = load i32, ptr %a_elem18, align 4
  %9 = mul i32 10, %a_val
  %q19 = load i32, ptr %q, align 4
  %i20 = load i32, ptr %i, align 4
  %10 = add i32 %i20, 1
  %11 = mul i32 %q19, %10
  %12 = add i32 %9, %11
  store i32 %12, ptr %x, align 4
  %i21 = load i32, ptr %i, align 4
  %x22 = load i32, ptr %x, align 4
  %i23 = load i32, ptr %i, align 4
  %13 = mul i32 2, %i23
  %14 = add i32 %13, 1
  %15 = srem i32 %x22, %14
  %a_elem24 = getelementptr [5000 x i32], ptr %a, i32 0, i32 %i21
  store i32 %15, ptr %a_elem24, align 4
  %x25 = load i32, ptr %x, align 4
  %i26 = load i32, ptr %i, align 4
  %16 = mul i32 2, %i26
  %17 = add i32 %16, 1
  %18 = sdiv i32 %x25, %17
  store i32 %18, ptr %q, align 4
  %i27 = load i32, ptr %i, align 4
  %19 = sub i32 %i27, 1
  store i32 %19, ptr %i, align 4
  br label %whilecond13

whileend15:                                       ; preds = %whilecond13
  %q28 = load i32, ptr %q, align 4
  %20 = srem i32 %q28, 10
  %a_elem29 = getelementptr [5000 x i32], ptr %a, i32 0, i32 0
  store i32 %20, ptr %a_elem29, align 4
  %q30 = load i32, ptr %q, align 4
  %21 = sdiv i32 %q30, 10
  store i32 %21, ptr %q, align 4
  %q31 = load i32, ptr %q, align 4
  %22 = icmp eq i32 %q31, 9
  br i1 %22, label %then32, label %else34

then32:                                           ; preds = %whileend15
  %nines33 = load i32, ptr %nines, align 4
  %23 = add i32 %nines33, 1
  store i32 %23, ptr %nines, align 4
  br label %ifcont59

else34:                                           ; preds = %whileend15
  %q35 = load i32, ptr %q, align 4
  %24 = icmp eq i32 %q35, 10
  br i1 %24, label %then36, label %else44

then36:                                           ; preds = %else34
  %predigit37 = load i32, ptr %predigit, align 4
  %25 = add i32 %predigit37, 1
  store i32 %25, ptr %predigit, align 4
  br label %whilecond38

whilecond38:                                      ; preds = %whilebody39, %then36
  %nines41 = load i32, ptr %nines, align 4
  %26 = icmp sgt i32 %nines41, 0
  br i1 %26, label %whilebody39, label %whileend40

whilebody39:                                      ; preds = %whilecond38
  %printfcall42 = call i32 (ptr, ...) @printf(ptr @fmt.1)
  %nines43 = load i32, ptr %nines, align 4
  %27 = sub i32 %nines43, 1
  store i32 %27, ptr %nines, align 4
  br label %whilecond38

whileend40:                                       ; preds = %whilecond38
  store i32 0, ptr %nines, align 4
  br label %ifcont58

else44:                                           ; preds = %else34
  %first45 = load i32, ptr %first, align 4
  %28 = icmp eq i32 %first45, 1
  br i1 %28, label %then46, label %else47

then46:                                           ; preds = %else44
  store i32 0, ptr %first, align 4
  br label %ifcont50

else47:                                           ; preds = %else44
  %predigit48 = load i32, ptr %predigit, align 4
  %printfcall49 = call i32 (ptr, ...) @printf(ptr @fmt.2, i32 %predigit48)
  br label %ifcont50

ifcont50:                                         ; preds = %else47, %then46
  br label %whilecond51

whilecond51:                                      ; preds = %whilebody52, %ifcont50
  %nines54 = load i32, ptr %nines, align 4
  %29 = icmp sgt i32 %nines54, 0
  br i1 %29, label %whilebody52, label %whileend53

whilebody52:                                      ; preds = %whilecond51
  %printfcall55 = call i32 (ptr, ...) @printf(ptr @fmt.3)
  %nines56 = load i32, ptr %nines, align 4
  %30 = sub i32 %nines56, 1
  store i32 %30, ptr %nines, align 4
  br label %whilecond51

whileend53:                                       ; preds = %whilecond51
  %q57 = load i32, ptr %q, align 4
  store i32 %q57, ptr %predigit, align 4
  store i32 0, ptr %nines, align 4
  br label %ifcont58

ifcont58:                                         ; preds = %whileend53, %whileend40
  br label %ifcont59

ifcont59:                                         ; preds = %ifcont58, %then32
  %j60 = load i32, ptr %j, align 4
  %31 = add i32 %j60, 1
  store i32 %31, ptr %j, align 4
  br label %whilecond7
}
