@IsTest
public with sharing class ContactChangeEventTriggerHelperTest {

    @IsTest
    static void validateChangeEventNotifications() {

        Test.enableChangeDataCapture();

        Contact con = new Contact(
            FirstName = 'Ankit',
            LastName = 'Jain',
            Email = 'ankitjain@test.com'
        );
        insert con;

        Test.getEventBus().deliver();

        Task[] taskList = [
            SELECT Id
            FROM Task
            WHERE Subject = 'New Contact is Created - Kindly do the action'
        ];

        System.assertEquals(
            1,
            taskList.size(),
            'During Insertion - Change Event is failed'
        );

        Contact queriedCon = [
            SELECT Id, FirstName, LastName, Email
            FROM Contact
            WHERE Id = :con.Id
        ];

        queriedCon.Email = 'techjourneywithankit@test.com';
        update queriedCon;

        Test.getEventBus().deliver();

        taskList = [
            SELECT Id
            FROM Task
            WHERE Subject = 'Email address of contact is changed - Kindly do the action'
        ];

        System.assertEquals(
            1,
            taskList.size(),
            'During Updation - Change Event is failed'
        );
    }
}