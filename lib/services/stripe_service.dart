import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/stripe_config.dart';

class StripeService {

static const Map<String, String> testTokens = {
'1473847498723454' : 'tok_visa',
'8717948573948574' : 'tok_visa_debit',
'7654298235737658' : 'tok_mastercard',
'7263547263548273' : 'tok_mastercard_debit',
'3245678931657899' : 'tok_changedDeclined',
'9034852945834598' : 'tok_changedDeclinedInsufficientFunds',
};

static Future <Map<String, dynamic>> processPayment ({
  required double amount,
  required String cardNumber,
  required String expMonth,
  required String expYear,
  required String cvc,
}) async {
  final amountInCentavos = (amount * 100).round().toString();
  final cleanCard = cardNumber.replaceAll('', '');
  final token = testTokens[cleanCard];

  if (token == null) {
      return <String, dynamic> {
        'success' : false,
        'error' : 'unknown test card',
      };
    }

    try {
      final response = await http.post(
        Uri.parse('${StripeConfig.apiUrl}/payments_intents'),
        headers: <String, String>{
          'Authorization': 'Bearer ${StripeConfig.secretKey}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },

        body: <String, String>{
          'amount' : amountInCentavos,
          'currency' : 'php',
          'payment_method_types[]' : 'card',
          'payment_method_data[type]' : 'card',
          'payment_method_data[card][token]' : token,
          'confirm' : 'true',
        }
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data ['status'] == 'succeeded') {
        return <String, dynamic>{
          'success' : true,
          'id': data['id'].toString(),
          'amount' : (data['amount'] as num) / 100,
          'status' : data['status'].toString(),
        };
      } else {
        final errorMsg = data['error'] is Map
          ? (data['error'] as Map)['message']?.toString() ?? 'payment failed'
          : 'payment failed';
        return <String, dynamic>{'success' : false, 'error' : errorMsg};
      }

    } catch (e) {
      return <String, dynamic> {
        'success' : false,
        'error' : e.toString(),
      };
    }
  }
}