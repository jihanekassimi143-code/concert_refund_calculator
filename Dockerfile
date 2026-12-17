FROM gcc:latest

WORKDIR /app

COPY concert_refund.c test.sh ./

RUN sed -i 's/\r$//' test.sh \
    && chmod +x test.sh \
    && gcc -Wall -Wextra -o concert_refund concert_refund.c -lm

CMD ["./test.sh"]