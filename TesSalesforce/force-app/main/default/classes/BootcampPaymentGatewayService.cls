public without sharing class BootcampPaymentGatewayService {

    public static HttpResponse getPayments() {
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://b80fe75a974b.ngrok-free.app/payments');
        request.setMethod('GET');
        request.setTimeout(120000);

        HttpResponse response = new HttpResponse();
        Http http = new Http();

        response = http.send(request);

        System.debug('res: ' + response);
        System.debug('body:' + response.getBody());
        return response;
    }

    public static HttpResponse getIdPayments(String paymentId) {
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://b80fe75a974b.ngrok-free.app/payments/' + paymentId);
        request.setMethod('GET');
        request.setTimeout(120000);

        HttpResponse response = new HttpResponse();
        Http http = new Http();

        response = http.send(request);

        System.debug('res: ' + response);
        System.debug('body:' + response.getBody());
        return response;
    }

    public static HttpResponse createNewPayment(String body) {

        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://b80fe75a974b.ngrok-free.app/payments');
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setBody(body);

        Http ht = new Http();
        HttpResponse res = ht.send(req);

        System.debug('res: ' + res);
        System.debug('body: ' + res.getBody());
        return res;
    }

    public static HttpResponse updatePayment(String body, String extId) {
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://b80fe75a974b.ngrok-free.app/payments/' + extId);
        req.setMethod('PATCH');
        req.setTimeout(120000);
        req.setBody(body);

        Http http = new Http();
        HttpResponse res = http.send(req);

        System.debug('res: ' + res);
        System.debug('body: ' + res.getBody());
        return res;
    }

    public static HttpResponse deletePayment(String extId) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://b80fe75a974b.ngrok-free.app/payments/' + extId);
        req.setMethod('DELETE');
        req.setTimeout(120000);

        Http http = new Http();
        HttpResponse res = http.send(req);

        System.debug('res: ' + res);
        System.debug('body: ' + res.getBody());
        return res;
    }
}