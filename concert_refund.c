#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct {
        int refund_percent;
        double gross_refund;
        double processing_fee;
        double final_refund;
        } RefundResult;

        static int base_percent_from_days(int days_before) {

            if (days_before > 30) {
                return 80;
            } 
            else if (days_before >= 15) {
                return 50;
            } 
            else if (days_before >= 8) {
                return 20;
            }
            return 0;
        }

        static RefundResult calculate_refund(
            int days_before,
            double ticket_price,
            int age,
            const char *method
        ) 

{
    RefundResult res = {0, 0.0, 0.0, 0.0};
    int pct = base_percent_from_days(days_before);

    if (pct > 0) {
        if (age < 18) {
            pct += 5;
        } 
        else if (age >= 60) {
            pct += 10;
        }
        if (pct > 100) {
            pct = 100;
        }
    }

    res.refund_percent = pct;
    res.gross_refund = ticket_price * (pct / 100.0);

    if (pct > 0 && ticket_price > 0.0) {
        int is_cash = (strcmp(method, "cash") == 0);
        double base_fee = is_cash ? 4.0 : 2.5;

        /* Youth (<18) pays no processing fee on eligible refunds */
        res.processing_fee = (age < 18) ? 0.0 : base_fee;

        double net = res.gross_refund - res.processing_fee;
        if (net < 0.0) {
            net = 0.0;
        }

        /* Cash payouts round down to whole dollars */
        if (is_cash) {
            net = floor(net);
        }

        res.final_refund = net;
    }

    return res;
}


int main(){
        
        double a;
        int b;

        printf("Enter ticket price: ");
        scanf("%lf", &a);

        printf("Enter days left for the concert: ");
        scanf("%d", &b);

        double price = a;
        int days = b;

        if (price < 0 ){
            printf("Invalid ticket price. please enter a positive value. \n");
            return 1;
        }
    
        if (days < 0 ){
            printf("Invalid number of days left. please enter a positive value. \n");
            return 1;
        }

        int age = 0;
        char method[16] = {0};

        printf("Enter attendee age: ");
        if (scanf("%d", &age) != 1 || age < 0 || age > 120) {
            printf("Invalid attendee age.\n");
            return 1;
        }

        printf("Enter refund method (cash or card): ");
        if (scanf("%15s", method) != 1 || (strcmp(method, "cash") != 0 && strcmp(method, "card") != 0)) {
            printf("Invalid refund method. Enter cash or card.\n");
            return 1;
        }

        RefundResult r = calculate_refund(days, price, age, method);

        printf("Refund Rate: %d%%\n", r.refund_percent);
        printf("Processing Fee: $%.2f\n", r.processing_fee);
        printf("Final Refund: $%.2f\n", r.final_refund);

    return 0;
}