public with sharing class CaseController {

    @AuraEnabled(cacheable=true)
    public static List<Case> getCases(Id accountId) {
        return [
            SELECT Id,
                   CaseNumber,
                   Subject,
                   Status,
                   Priority,
                   AccountId
            FROM Case
            WHERE AccountId = :accountId
            ORDER BY CreatedDate DESC
        ];
    }
}