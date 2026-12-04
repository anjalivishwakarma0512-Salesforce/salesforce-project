public with sharing class ContactController {

    @AuraEnabled(cacheable=true)
    public static List<Contact> searchContacts(String searchKey) {

        if (String.isBlank(searchKey)) {
            return new List<Contact>();
        }

        String key = '%' + searchKey.trim() + '%';

        return [
            SELECT Id, FirstName, LastName, Email, Phone
            FROM Contact
            WHERE FirstName LIKE :key
               OR LastName LIKE :key
               OR Email LIKE :key
            ORDER BY LastName
            LIMIT 50
        ];
    }

    @AuraEnabled
    public static void deleteContact(Id contactId) {

        Contact con = [
            SELECT Id
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];

        delete con;
    }
}