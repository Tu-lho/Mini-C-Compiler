// pidigits.c - First N digits of Pi in Mini-C
// Uses the unbounded integer-only spigot algorithm
// (Rabinowitz & Wagon, "A Spigot Algorithm for the Digits of Pi", 1995)
// Usage: ./pidigits 10  =>  3141592653
// AI Tool used: Claude (Anthropic)

int main(int argc, char **argv) {
    int n;
    n = atoi(argv[1]);

    if (n <= 0) {
        printf("\n");
        return 0;
    }

    int len;
    len = (n * 10) / 3 + 1;

    // Fixed-capacity working array (Mini-C arrays need a compile-time size).
    // 5000 cells comfortably covers len for any n used in this assignment.
    int a[5000];

    int i;
    i = 0;
    while (i < len) {
        a[i] = 2;
        i = i + 1;
    }

    int nines;
    int predigit;
    int first;
    nines = 0;
    predigit = 0;
    first = 1;

    int j;
    j = 0;
    while (j < n) {
        int q;
        q = 0;

        i = len - 1;
        while (i >= 0) {
            int x;
            x = 10 * a[i] + q * (i + 1);
            a[i] = x % (2 * i + 1);
            q = x / (2 * i + 1);
            i = i - 1;
        }

        a[0] = q % 10;
        q = q / 10;

        if (q == 9) {
            nines = nines + 1;
        } else {
            if (q == 10) {
                predigit = predigit + 1;
                while (nines > 0) {
                    printf("0");
                    nines = nines - 1;
                }
                nines = 0;
            } else {
                if (first == 1) {
                    first = 0;
                } else {
                    printf("%d", predigit);
                }
                while (nines > 0) {
                    printf("9");
                    nines = nines - 1;
                }
                predigit = q;
                nines = 0;
            }
        }

        j = j + 1;
    }

    printf("%d", predigit);
    printf("\n");
    return 0;
}
