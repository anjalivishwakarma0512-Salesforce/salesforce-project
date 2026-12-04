public with sharing class CaseClosedEmailInvoker {

    public class Request {
        @InvocableVariable(required=true)
        public Id caseId;
    }

    @InvocableMethod(label='Send Case Closed Email')
    public static void sendEmail(List<Request> requests) {

        Set<Id> caseIds = new Set<Id>();

        for(Request req : requests){
            caseIds.add(req.caseId);
        }

        Map<Id, Case> caseMap = new Map<Id, Case>(
            [
                SELECT Id,
                       CreatedById,
                       CreatedBy.Email
                FROM Case
                WHERE Id IN :caseIds
            ]
        );

        EmailTemplate template =
            [
                SELECT Id
                FROM EmailTemplate
                WHERE DeveloperName='Case_Closed_Notification'
                LIMIT 1
            ];

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for(Request req : requests){

            Case c = caseMap.get(req.caseId);

            Messaging.SingleEmailMessage mail =
                Messaging.renderStoredEmailTemplate(
                    template.Id,
                    c.CreatedById,
                    c.Id
                );

            mail.setToAddresses(
                new List<String>{ c.CreatedBy.Email }
            );

            mail.setTargetObjectId(null);

            emails.add(mail);
        }

        if(!emails.isEmpty()){
            Messaging.sendEmail(emails);
        }

    }

}