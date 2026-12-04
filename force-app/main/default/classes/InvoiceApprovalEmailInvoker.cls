public with sharing class InvoiceApprovalEmailInvoker {

    public class Request {

        @InvocableVariable(required=true)
        public Id invoiceId;

        @InvocableVariable(required=true)
        public Id managerUserId;
    }

    @InvocableMethod(label='Send Invoice Approval Email')
    public static void sendApprovalEmail(List<Request> requests) {

        List<Messaging.SingleEmailMessage> emails =
            new List<Messaging.SingleEmailMessage>();

        Set<Id> invoiceIds = new Set<Id>();
        Set<Id> userIds = new Set<Id>();

        for (Request req : requests) {
            invoiceIds.add(req.invoiceId);
            userIds.add(req.managerUserId);
        }

        Map<Id, Custom_Invoice__c> invoices =
            new Map<Id, Custom_Invoice__c>([
                SELECT Id,
                       Name,
                       Amount__c,
                       Status__c,
                       Opportunity__c,
                       Account__c
                FROM Custom_Invoice__c
                WHERE Id IN :invoiceIds
        ]);

        Map<Id, User> managers =
            new Map<Id, User>([
                SELECT Id, Name, Email
                FROM User
                WHERE Id IN :userIds
        ]);

        for (Request req : requests) {

            Custom_Invoice__c invoice =
                invoices.get(req.invoiceId);

            User manager =
                managers.get(req.managerUserId);

            if (invoice == null || manager == null ||
                String.isBlank(manager.Email)) {
                continue;
            }

            String invoiceUrl =
    'https://pletratechnologiesindia3-dev-ed.develop.lightning.force.com/lightning/r/gruslabs__Invoice_Custom__c/'
    + invoice.Id
    + '/view';
            
            String approveUrl =
    'https://pletratechnologiesindia3-dev-ed.develop.lightning.force.com/lightning/flow/Invoice_Approve_Flow?flow__invoiceId='
    + invoice.Id;

String rejectUrl =
    'https://pletratechnologiesindia3-dev-ed.develop.lightning.force.com/lightning/flow/Invoice_Reject_Flow?flow__invoiceId='
    + invoice.Id;

            String body =
    '<html><body>' +

    '<p>Hello ' + manager.Name + ',</p>' +

    '<p>An invoice is waiting for your approval.</p>' +

    '<table border="1" cellpadding="5">' +

    '<tr>' +
    '<td><b>Invoice</b></td>' +
    '<td><a href="' + invoiceUrl + '">' +
    invoice.Name +
    '</a></td>' +
    '</tr>' +

    '<tr>' +
    '<td><b>Amount</b></td>' +
    '<td>' + String.valueOf(invoice.Amount__c) + '</td>' +
    '</tr>' +

    '<tr>' +
    '<td><b>Status</b></td>' +
    '<td>' + invoice.Status__c + '</td>' +
    '</tr>' +

    '</table>' +

    '<br/><br/>' +

    '<a href="' + approveUrl + '"' +
    ' style="background:#2e844a;color:white;' +
    'padding:10px 20px;text-decoration:none;">' +
    'Approve' +
    '</a>' +

    '&nbsp;&nbsp;' +

    '<a href="' + rejectUrl + '"' +
    ' style="background:#ba0517;color:white;' +
    'padding:10px 20px;text-decoration:none;">' +
    'Reject' +
    '</a>' +

    '<br/><br/>' +

    '<p>Thank you.</p>' +

    '</body></html>';
            Messaging.SingleEmailMessage email =
                new Messaging.SingleEmailMessage();

            email.setToAddresses(
                new List<String>{ manager.Email }
            );

            email.setSubject(
                'Invoice Approval Required - ' + invoice.Name
            );

            email.setHtmlBody(body);

            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}