; ModuleID = 'tests/factor.c'
source_filename = "tests/factor.c"

@fmt = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1
@fmt.1 = private unnamed_addr constant [2 x i8] c" \00", align 1
@fmt.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@fmt.3 = private unnamed_addr constant [2 x i8] c" \00", align 1
@fmt.4 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@fmt.5 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1

declare i32 @printf(ptr, ...)

declare i32 @atoi(ptr)

define i32 @main(i32 %argc, ptr %argv) {
entry:
  %d = alloca i32, align 4
  %first = alloca i32, align 4
  %n = alloca i32, align 4
  store i32 0, ptr %n, align 4
  %argvptr = getelementptr ptr, ptr %argv, i32 1
  %argvload = load ptr, ptr %argvptr, align 8
  %atoitmp = call i32 @atoi(ptr %argvload)
  store i32 %atoitmp, ptr %n, align 4
  %n1 = load i32, ptr %n, align 4
  %0 = icmp sle i32 %n1, 1
  br i1 %0, label %then, label %else

then:                                             ; preds = %entry
  %n2 = load i32, ptr %n, align 4
  %printfcall = call i32 (ptr, ...) @printf(ptr @fmt, i32 %n2)
  ret i32 0

else:                                             ; preds = %entry
  br label %ifcont

ifcont:                                           ; preds = %else
  store i32 0, ptr %first, align 4
  store i32 1, ptr %first, align 4
  store i32 0, ptr %d, align 4
  store i32 2, ptr %d, align 4
  br label %whilecond

whilecond:                                        ; preds = %whileend8, %ifcont
  %d3 = load i32, ptr %d, align 4
  %d4 = load i32, ptr %d, align 4
  %1 = mul i32 %d3, %d4
  %n5 = load i32, ptr %n, align 4
  %2 = icmp sle i32 %1, %n5
  br i1 %2, label %whilebody, label %whileend

whilebody:                                        ; preds = %whilecond
  br label %whilecond6

whileend:                                         ; preds = %whilecond
  %n21 = load i32, ptr %n, align 4
  %3 = icmp sgt i32 %n21, 1
  br i1 %3, label %then22, label %else30

whilecond6:                                       ; preds = %ifcont15, %whilebody
  %n9 = load i32, ptr %n, align 4
  %d10 = load i32, ptr %d, align 4
  %4 = srem i32 %n9, %d10
  %5 = icmp eq i32 %4, 0
  br i1 %5, label %whilebody7, label %whileend8

whilebody7:                                       ; preds = %whilecond6
  %first11 = load i32, ptr %first, align 4
  %6 = icmp eq i32 %first11, 1
  br i1 %6, label %then12, label %else13

whileend8:                                        ; preds = %whilecond6
  %d20 = load i32, ptr %d, align 4
  %7 = add i32 %d20, 1
  store i32 %7, ptr %d, align 4
  br label %whilecond

then12:                                           ; preds = %whilebody7
  store i32 0, ptr %first, align 4
  br label %ifcont15

else13:                                           ; preds = %whilebody7
  %printfcall14 = call i32 (ptr, ...) @printf(ptr @fmt.1)
  br label %ifcont15

ifcont15:                                         ; preds = %else13, %then12
  %d16 = load i32, ptr %d, align 4
  %printfcall17 = call i32 (ptr, ...) @printf(ptr @fmt.2, i32 %d16)
  %n18 = load i32, ptr %n, align 4
  %d19 = load i32, ptr %d, align 4
  %8 = sdiv i32 %n18, %d19
  store i32 %8, ptr %n, align 4
  br label %whilecond6

then22:                                           ; preds = %whileend
  %first23 = load i32, ptr %first, align 4
  %9 = icmp eq i32 %first23, 1
  br i1 %9, label %then24, label %else25

then24:                                           ; preds = %then22
  store i32 0, ptr %first, align 4
  br label %ifcont27

else25:                                           ; preds = %then22
  %printfcall26 = call i32 (ptr, ...) @printf(ptr @fmt.3)
  br label %ifcont27

ifcont27:                                         ; preds = %else25, %then24
  %n28 = load i32, ptr %n, align 4
  %printfcall29 = call i32 (ptr, ...) @printf(ptr @fmt.4, i32 %n28)
  br label %ifcont31

else30:                                           ; preds = %whileend
  br label %ifcont31

ifcont31:                                         ; preds = %else30, %ifcont27
  %printfcall32 = call i32 (ptr, ...) @printf(ptr @fmt.5)
  ret i32 0
}
