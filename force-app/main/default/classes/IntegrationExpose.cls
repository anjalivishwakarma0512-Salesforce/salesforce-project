@RestResource(urlMapping='/DataAvailable/*')
Global class IntegrationExpose {

    @httpget
    global static Contact getContact(){
        Contact con = [Select Id, name from Contact where Id = '003g500000VMGUzAAP'];
        System.debug('RESULT--->'+con);
        return con;
    }
}