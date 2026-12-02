#include <stdio.h>
#include <stdlib.h>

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

        double refund_ammount = 0.0;

        if (days > 30){
            refund_ammount = price * 0.8; // 80% refund 
        }

        else if(days < 30 && days > 15){
            refund_ammount = price * 0.5; // 50% refund
        }

        else if(days < 15 && days > 8){
            refund_ammount = price * 0.2; // 20% refund
        }

        else if(days < 8 && days >=0){
            refund_ammount = 0; // no refund
        }

        printf("Refund amount: %.2f\n", refund_ammount);
        return 0;
    }