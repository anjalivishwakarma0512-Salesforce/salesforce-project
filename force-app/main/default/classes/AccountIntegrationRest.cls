@RestResource(urlMapping='/integration/accounts/*')
global without sharing class AccountIntegrationRest {

    @HttpPost
    global static void createAccount() {

        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            // Read request body
            String requestBody = req.requestBody.toString();

            // Convert JSON into Account
            Account acc = (Account) JSON.deserialize(
                requestBody,
                Account.class
            );

            // Validate required field
            if (String.isBlank(acc.Name)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(
                    JSON.serialize(new Map<String, Object>{
                        'success' => false,
                        'message' => 'Account Name is required'
                    })
                );
                return;
            }

            // Create Account
            insert acc;

            // Success response
            res.statusCode = 201;
            res.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, Object>{
                    'success' => true,
                    'message' => 'Account created successfully',
                    'accountId' => acc.Id,
                    'accountName' => acc.Name
                })
            );

        } catch (Exception e) {

            res.statusCode = 500;

            res.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, Object>{
                    'success' => false,
                    'message' => e.getMessage()
                })
            );
        }
    }
}