public with sharing class InvoiceApprovalController {

    @AuraEnabled
    public static String processApproval(String invoiceId, String actionType) {

        if(String.isBlank(invoiceId)){
            throw new AuraHandledException('Invoice Id is required.');
        }

        if(String.isBlank(actionType)){
            throw new AuraHandledException('Action Type is required.');
        }

        Custom_Invoice__c invoice = [
            SELECT Id,
                   Name,
                   Status__c
            FROM Custom_Invoice__c
            WHERE Id = :invoiceId
            LIMIT 1
        ];

        if(actionType == 'approve'){
            invoice.Status__c = 'Approved';
        }
        else if(actionType == 'reject'){
            invoice.Status__c = 'Rejected';
        }
        else{
            throw new AuraHandledException('Invalid Action.');
        }

        update invoice;

        return invoice.Status__c;
    }

}