
import 'package:reflore/model/user_data.dart';

import '../../../model/base_response/request_response.dart';
import '../../common/utilites/logger.dart';
import '../base/base_api_service.dart';
import '../end_point/end_point.dart';

abstract class LoginAPI{

  Future<RequestResponse<UserData>> login(Map<String,dynamic> data,Map<String,dynamic> param);
}
class LoginService extends BaseAPIService implements LoginAPI{
  LoginService();

  @override
  Future<RequestResponse<UserData>> login(Map<String,dynamic> data,Map<String,dynamic> param) {
    return make(RequestType.POST, EndPoints.login, body: data,params: param,contentType: ContentType.json)
        .then((result) {

           String fullUrl = '${EndPoints.login.base}${EndPoints.login.path}';

    // If query parameters are present, append them to the URL
    if (param.isNotEmpty) {
      final queryString = Uri(queryParameters: param).query;
      fullUrl = '$fullUrl?$queryString';
    }

    // Print the complete URL
    print('Complete Login URL: $fullUrl');
    
           print('Login parameteres: $data');
           print('Login parameteres: $param');
           print('Login End point: ${EndPoints.login}');
      if (result.data != null) {
        var data=UserData.fromJson(result.data);
        return RequestResponse(data: data);
      } else {
        return RequestResponse(error: result.error);
      }
    });
  }



}