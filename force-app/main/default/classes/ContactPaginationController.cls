public with sharing class ContactPaginationController {

    private static final Integer PAGE_SIZE = 50;

    public class ContactPage {

        @AuraEnabled
        public List<Contact> records;

        @AuraEnabled
        public Boolean hasMore;

        @AuraEnabled
        public String nextCursor;

        public ContactPage(
            List<Contact> records,
            Boolean hasMore,
            String nextCursor
        ) {
            this.records = records;
            this.hasMore = hasMore;
            this.nextCursor = nextCursor;
        }
    }

    @AuraEnabled(cacheable=true)
    public static ContactPage getContacts(String lastContactId) {

        List<Contact> contacts;

        if (String.isBlank(lastContactId)) {

            contacts = [
                SELECT
                    Id,
                    FirstName,
                    LastName,
                    Email,
                    Phone,
                    Account.Name
                FROM Contact
                ORDER BY Id
                LIMIT :PAGE_SIZE + 1
            ];

        } else {

            Id cursorId = (Id) lastContactId;

            contacts = [
                SELECT
                    Id,
                    FirstName,
                    LastName,
                    Email,
                    Phone,
                    Account.Name
                FROM Contact
                WHERE Id > :cursorId
                ORDER BY Id
                LIMIT :PAGE_SIZE + 1
            ];
        }

        Boolean hasMore = contacts.size() > PAGE_SIZE;

        if (hasMore) {
            contacts.remove(contacts.size() - 1);
        }

        String nextCursor = null;

        if (!contacts.isEmpty()) {
            nextCursor = contacts[contacts.size() - 1].Id;
        }

        return new ContactPage(
            contacts,
            hasMore,
            nextCursor
        );
    }
}