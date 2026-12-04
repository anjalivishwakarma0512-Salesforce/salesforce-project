public with sharing class OrderScreenController {
    
    @AuraEnabled(cacheable=true)
    public static Boolean isNewOrderScreenEnabled() {
        // Fetch the record using its DeveloperName (no SOQL limit used)
        Feature_Toggle__mdt toggle = Feature_Toggle__mdt.getInstance('New_Order_Screen');
        
        // Safely return the checkbox value (defaults to false if record is missing)
        return (toggle != null && toggle.Is_Enabled__c);
    }
}