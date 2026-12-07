# concert_refund_calculator


### the main idea:
The idea of this is to calculate the ammount youll get after asking for a refund for a concert but depending on how many days are left for that concert.
if there are more than 30 days left, than youll get an 80% discount, if there are between 30 and 15 days left, than you will  get a 50%, if the days left are between 15 and 8 than you get a 20% refund. if less than 8 days than you don't get a refund. you only need to enter the price of your ticket, and how many days are left before the concert. if you enter a negative or null value for each of these rubrics than the interface will won't proceed with the calculation and will ask you to enter positive values. 


### git ignore explanation:
        What it does: Tells Git which generated files, temporary artifacts, and OS/editor clutter to leave out of commits so the repository stays clean.What it ignores here: Compiled binaries (such as concert_refund and concert_refund.exe), object files (*.o), and local editor or OS files.

Why it matters for DevOps: Prevents machine-specific build outputs from polluting Git history or conflicting across Windows, WSL, Linux, and CI/CD runners—source files (concert_refund.c, test.sh, Dockerfile, README.md) stay tracked while build artifacts get generated fresh during compilation or container builds.

### test.sh explanation
Instead of typing inputs by hand and checking the terminal output yourself every time you change your C code, this file automates compiling and testing the program in one go. 

        1. Builds a fresh copy of the program: It runs `gcc` on `concert_refund.c` so it's always testing the latest saved code, not an old compiled version.
        2. Feeds fake user answers into `scanf`.
        3. Reads what your program printed back: 
        4. Reports pass or fail:
            * If the number matches what's expected, it prints `[PASS]` and moves to the next test case.
            * If a number is wrong, it prints `[FAIL]`, shows what it expected vs. what the code actually printed, and stops right away so you know what to fix.
        5. Finishes with a green light: If every single `run_test` line makes it through without failing, it prints `All C tests passed!`.



### Docker
* **Containerized Environment:** Uses a Linux `gcc` base image so compilation and testing run consistently across Windows, WSL, Linux, and CI pipelines.
* **Automated Setup:** Copies `concert_refund.c` and `test.sh` into `/app`, removes Windows `\r` line endings from `test.sh`, and sets execute permissions during `docker build`.
* **Build & Test Execution:** Building with `docker build -t concert-refund .` and running with `docker run --rm concert-refund` compiles the program, runs `./test.sh`, and cleans up the container automatically afterward.





