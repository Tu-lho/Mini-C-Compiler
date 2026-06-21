// isprime.c - Prime Number Check in Mini-C
// Usage: ./isprime 17  =>  true
// AI Tool used: Claude (Anthropic)

int isPrime(int n) {
    if (n < 2) {
        return 0;
    }
    if (n == 2) {
        return 1;
    }
    if (n % 2 == 0) {
        return 0;
    }
    int i;
    i = 3;
    while (i * i <= n) {
        if (n % i == 0) {
            return 0;
        }
        i = i + 2;
    }
    return 1;
}

int main(int argc, char **argv) {
    int n;
    n = atoi(argv[1]);

    if (isPrime(n)) {
        printf("true\n");
    } else {
        printf("false\n");
    }
    return 0;
}
