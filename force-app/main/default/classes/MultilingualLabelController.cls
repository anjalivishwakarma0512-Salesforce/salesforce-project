/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : MultilingualLabelController
 * Author          : <YourName>
 * Created Date    : Nov 23, 2026
 * Last Modified By: <YourName>
 * Last Modified On: Nov 23, 2026
 * Description     : This class implements for......
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Nov 23, 2026  │ <YourName>   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public with sharing class MultilingualLabelController {
    @AuraEnabled(cacheable=true)
    public static String getTranslatedMessage(String languageCode) {
        // Parameters: (namespace, labelName, languageCode)
        // Pass '' or null for namespace if your org doesn't use a registered namespace
        return System.Label.get('', 'Message', languageCode);
    }
}