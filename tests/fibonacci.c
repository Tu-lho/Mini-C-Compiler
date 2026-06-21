// fibonacci.c - Fibonacci Number in Mini-C
// Usage: ./fibonacci 10  =>  55
// AI Tool used: Claude (Anthropic)

int fibonacci(int n) {
    if (n <= 0) {
        return 0;
    }
    if (n == 1) {
        return 1;
    }
    int a;
    int b;
    int temp;
    int i;
    a = 0;
    b = 1;
    i = 2;
    while (i <= n) {
        temp = a + b;
        a = b;
        b = temp;
        i = i + 1;
    }
    return b;
}

int main(int argc, char **argv) {
    int n;
    n = atoi(argv[1]);
    int result;
    result = fibonacci(n);
    printf("%d\n", result);
    return 0;
}
