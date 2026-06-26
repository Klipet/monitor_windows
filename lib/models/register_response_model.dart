class RegisterResponseModel{
  final int errorCode;
  final String errorMessage;
  final AppDataModel appData;

  RegisterResponseModel({
    required this.errorCode,
    required this.errorMessage,
    required this.appData,
  });
  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      errorCode: json['ErrorCode'],
      errorMessage: json['ErrorMessage'] ?? '',
      appData: AppDataModel.fromJson(json['AppData']),
    );
  }
}
class AppDataModel {
  final String licenseCode;
  final String licenseID;
  final int status;
  final String company;
  final String idNo;
  final int module;
  final List<int> picture;
  final int product;
  final String serverDateTime;
  final String uri;

  AppDataModel({
    required this.licenseCode,
    required this.licenseID,
    required this.status,
    required this.company,
    required this.idNo,
    required this.module,
    required this.picture,
    required this.product,
    required this.serverDateTime,
    required this.uri,
  });

  factory AppDataModel.fromJson(Map<String, dynamic> json) {
    return AppDataModel(
      licenseCode: json['LicenseCode'] ?? '',
      licenseID: json['LicenseID']?? '',
      status: json['Status']?? 0,
      company: json['Company']?? '',
      idNo: json['IDNO']?? '',
      module: json['Module']?? 0,
      picture: json['Picture'] != null ? List<int>.from(json['Picture']) : [],
      product: json['Product']?? 0,
      serverDateTime: json['ServerDateTime']?? '',
      uri: json['URI']?? '',
    );
  }
}