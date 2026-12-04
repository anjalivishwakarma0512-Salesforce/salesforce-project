public with sharing class PatientController {

    @AuraEnabled(cacheable=true)
    public static List<Patient__c> searchPatients(String searchKey) {

        if (String.isBlank(searchKey)) {
            return new List<Patient__c>();
        }

        String searchPattern = '%' + searchKey.trim() + '%';

        return [
            SELECT Id,
                   Name,
                   Date_of_Birth__c,
                   Phone__c,
                   Email__c
            FROM Patient__c
            WHERE Name LIKE :searchPattern
            ORDER BY Name
            LIMIT 20
        ];
    }


    @AuraEnabled(cacheable=true)
public static Patient__c getPatientDetails(Id patientId) {

    if (patientId == null) {
        return null;
    }

    return [
        SELECT
            Id,
            Name,

            First_Name__c,
            Last_Name__c,
            Date_of_Birth__c,
            Email__c,
            Phone__c,
            Insurance_Tier__c,

            Total_Visits__c,
            Last_Visit_Date__c,
            Days_Since_Last_Visit__c,

            Home_Clinic__c,

           // Medical_Information__c,

            OwnerId,
            Owner.Name,

            CurrencyIsoCode,

            CreatedById,
            CreatedBy.Name,

            LastModifiedById,
            LastModifiedBy.Name

        FROM Patient__c
        WHERE Id = :patientId
        LIMIT 1
    ];
}
}