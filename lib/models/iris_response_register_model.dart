enum DeviceStatus { unregistered, registered, inactive, unknown }

extension DeviceStatusX on DeviceStatus {
  static DeviceStatus fromJson(String? value) {
    switch (value) {
      case 'Registered':   return DeviceStatus.registered;
      case 'Inactive':     return DeviceStatus.inactive;
      case 'Unregistered': return DeviceStatus.unregistered;
      default:             return DeviceStatus.unknown;
    }
  }
}

// --------------- Root Response ---------------

class IrisResponseRegisterModel {
  final int errorCode;
  final String? message;
  final RegisteredDevice? data;

  const IrisResponseRegisterModel({
    required this.errorCode,
    this.message,
    this.data,
  });

  factory IrisResponseRegisterModel.fromJson(Map<String, dynamic> json) {
    return IrisResponseRegisterModel(
      errorCode: json['errorCode'] as int? ?? 0,
      message:   json['message']   as String?,
      data: json['data'] != null
          ? RegisteredDevice.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

// --------------- Registered Device ---------------

class RegisteredDevice {
  final int? id;
  final String? name;
  final String? deviceKey;
  final String? pairingCode;
  final int? companyId;
  final int? tenantId;
  final String? tenantName;
  final int? deviceGroupId;
  final String? deviceGroupName;
  final int? playerProfileId;
  final String? playerProfileName;
  final DeviceStatus status;
  final String? osType;
  final String? orientation;
  final int resolutionWidth;
  final int resolutionHeight;
  final String? location;
  final String? tags;
  final DateTime? lastHeartbeat;
  final bool isRegistered;
  final int ramMb;
  final int storageMb;
  final int cpuCores;
  final int recommendedResolutionWidth;
  final int recommendedResolutionHeight;
  final bool hasSettingsPassword;
  final String? profileClearedReason;

  const RegisteredDevice({
    this.id,
    this.name,
    this.deviceKey,
    this.pairingCode,
    this.companyId,
    this.tenantId,
    this.tenantName,
    this.deviceGroupId,
    this.deviceGroupName,
    this.playerProfileId,
    this.playerProfileName,
    this.status = DeviceStatus.unregistered,
    this.osType,
    this.orientation,
    this.resolutionWidth = 0,
    this.resolutionHeight = 0,
    this.location,
    this.tags,
    this.lastHeartbeat,
    this.isRegistered = false,
    this.ramMb = 0,
    this.storageMb = 0,
    this.cpuCores = 0,
    this.recommendedResolutionWidth = 0,
    this.recommendedResolutionHeight = 0,
    this.hasSettingsPassword = false,
    this.profileClearedReason,
  });

  factory RegisteredDevice.fromJson(Map<String, dynamic> json) {
    return RegisteredDevice(
      id:                          json['id']                          as int?,
      name:                        json['name']                        as String?,
      deviceKey:                   json['deviceKey']                   as String?,
      pairingCode:                 json['pairingCode']                 as String?,
      companyId:                   json['companyId']                   as int?,
      tenantId:                    json['tenantId']                    as int?,
      tenantName:                  json['tenantName']                  as String?,
      deviceGroupId:               json['deviceGroupId']               as int?,
      deviceGroupName:             json['deviceGroupName']             as String?,
      playerProfileId:             json['playerProfileId']             as int?,
      playerProfileName:           json['playerProfileName']           as String?,
      status:                      DeviceStatusX.fromJson(json['status'] as String?),
      osType:                      json['osType']                      as String?,
      orientation:                 json['orientation']                 as String?,
      resolutionWidth:             json['resolutionWidth']             as int? ?? 0,
      resolutionHeight:            json['resolutionHeight']            as int? ?? 0,
      location:                    json['location']                    as String?,
      tags:                        json['tags']                        as String?,
      lastHeartbeat: json['lastHeartbeat'] != null
          ? DateTime.tryParse(json['lastHeartbeat'] as String)
          : null,
      isRegistered:                json['isRegistered']                as bool? ?? false,
      ramMb:                       json['ramMb']                       as int? ?? 0,
      storageMb:                   json['storageMb']                   as int? ?? 0,
      cpuCores:                    json['cpuCores']                    as int? ?? 0,
      recommendedResolutionWidth:  json['recommendedResolutionWidth']  as int? ?? 0,
      recommendedResolutionHeight: json['recommendedResolutionHeight'] as int? ?? 0,
      hasSettingsPassword:         json['hasSettingsPassword']         as bool? ?? false,
      profileClearedReason:        json['profileClearedReason']        as String?,
    );
  }
}