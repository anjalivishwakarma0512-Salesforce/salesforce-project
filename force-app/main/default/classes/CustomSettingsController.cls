public with sharing class CustomSettingsController {

    // Fetch all records from List Custom Setting: Phone_codes__c
    @AuraEnabled(cacheable=true)
    public static List<Phone_codes__c> getPhoneCodes() {
        return Phone_codes__c.getAll().values();
    }

    // Fetch Hierarchy Custom Setting: Discount_Offer__c (resolves User -> Profile -> Org Default)
    @AuraEnabled(cacheable=true)
    public static Discount_Offer__c getDiscountOffer() {
        return Discount_Offer__c.getInstance();
    }
}