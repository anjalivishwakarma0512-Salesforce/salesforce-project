public class OS_ApexExample implements System.Callable {

    public Object call(String methodName, Map<String, Object> input) {
        if (methodName == 'testExample') {
            testExample(input);
        }
        return null;
    }

    public static Object testExample(Map<String, Object> data) {
        System.debug('inputs' + data);
        System.debug('inputs' + (Map<String, Object>) data.get('input'));

        Map<String, Object> output = new Map<String, Object>();
        output.put('Name', 'Anjali_from_Apex');

        data.put('output', output);

        return null;
    }
}