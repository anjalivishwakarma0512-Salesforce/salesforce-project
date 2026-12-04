global with sharing class MyPicklistOptions implements Callable {

    global Object call(String action, Map<String, Object> args) {

        Map<String, Object> input = (Map<String, Object>) args.get('input');
        Map<String, Object> output = (Map<String, Object>) args.get('output');
        Map<String, Object> options = (Map<String, Object>) args.get('options');

        invokeMethod(action, input, output, options);

        return output;
    }

    global Boolean invokeMethod(
        String methodName,
        Map<String, Object> input,
        Map<String, Object> output,
        Map<String, Object> options
    ) {

        if (methodName == 'AccountNames') {

            List<Map<String, String>> uiOptions = new List<Map<String, String>>();

            for (Account acc : [
                SELECT Id, Name
                FROM Account
                ORDER BY Name
            ]) {
                Map<String, String> tempMap = new Map<String, String>();
                tempMap.put('name', acc.Id);
                tempMap.put('value', acc.Name);
                uiOptions.add(tempMap);
            }

            output.put('options', uiOptions);

        }
        else if (methodName == 'ContactNames') {

            List<Map<String, String>> uiOptions = new List<Map<String, String>>();

            for (Contact con : [
                SELECT Id, Name
                FROM Contact
                ORDER BY Name
            ]) {
                Map<String, String> tempMap = new Map<String, String>();
                tempMap.put('name', con.Id);
                tempMap.put('value', con.Name);
                uiOptions.add(tempMap);
            }

            output.put('options', uiOptions);
        }

        return true;
    }
}