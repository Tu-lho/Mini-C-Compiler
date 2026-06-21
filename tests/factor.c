// factor.c - Prime Factorization in Mini-C
// Usage: ./factor 84  =>  2 2 3 7
// AI Tool used: Claude (Anthropic)

int main(int argc, char **argv) {
    int n;
    n = atoi(argv[1]);

    if (n <= 1) {
        printf("%d\n", n);
        return 0;
    }

    int first;
    first = 1;

    int d;
    d = 2;
    while (d * d <= n) {
        while (n % d == 0) {
            if (first == 1) {
                first = 0;
            } else {
                printf(" ");
            }
            printf("%d", d);
            n = n / d;
        }
        d = d + 1;
    }

    if (n > 1) {
        if (first == 1) {
            first = 0;
        } else {
            printf(" ");
        }
        printf("%d", n);
    }

    printf("\n");
    return 0;
}
