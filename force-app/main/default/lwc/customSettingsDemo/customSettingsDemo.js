import { LightningElement, wire } from 'lwc';
import getPhoneCodes from '@salesforce/apex/CustomSettingsController.getPhoneCodes';
import getDiscountOffer from '@salesforce/apex/CustomSettingsController.getDiscountOffer';

export default class CustomSettingsDemo extends LightningElement {
    countryOptions = [];
    selectedCode = '';
    phoneNumber = '';

    basePrice = 1000;
    customerType = '';
    discountAmount = 0;

    // 1. Load Phone_codes__c (List)
    @wire(getPhoneCodes)
    wiredPhoneCodes({ data, error }) {
        if (data) {
            this.countryOptions = data.map(item => ({
                label: `${item.Name} (+${item.Code__c})`,
                value: String(item.Code__c) // Convert Number(18,0) to String for combobox
            }));
        } else if (error) {
            console.error('Error loading Phone_codes__c:', error);
        }
    }

    // 2. Load Discount_Offer__c (Hierarchy)
    @wire(getDiscountOffer)
    wiredDiscount({ data, error }) {
        if (data) {
            this.customerType = data.Customer_Type__c || 'Standard';
            this.discountAmount = data.Discount__c || 0;
        } else if (error) {
            console.error('Error loading Discount_Offer__c:', error);
        }
    }

    handleCountryChange(event) {
        this.selectedCode = event.detail.value;
    }

    handlePhoneChange(event) {
        this.phoneNumber = event.target.value;
    }

    handlePriceChange(event) {
        this.basePrice = Number(event.target.value) || 0;
    }

    get formattedPhone() {
        return this.selectedCode ? `+${this.selectedCode} ${this.phoneNumber}` : this.phoneNumber;
    }

    get finalPrice() {
        // Subtract flat INR discount (prevent negative total)
        const total = Math.max(0, this.basePrice - this.discountAmount);
        return total.toFixed(2);
    }
}