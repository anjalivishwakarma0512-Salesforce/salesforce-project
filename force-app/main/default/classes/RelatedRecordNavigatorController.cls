/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : RelatedRecordNavigatorController
 * Author          : <YourName>
 * Created Date    : Sep 8, 2026
 * Last Modified By: <YourName>
 * Last Modified On: Sep 8, 2026
 * Description     : This class implements for......
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Sep 8, 2026  │ <YourName>   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public with sharing class RelatedRecordNavigatorController {

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> getRelatedOpportunities(
        Id accountId
    ) {

        if (accountId == null) {
            return new List<Opportunity>();
        }

        return [
            SELECT
                Id,
                Name,
                StageName,
                Amount,
                CloseDate
            FROM Opportunity
            WHERE AccountId = :accountId
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
    }
}