
enum OsType { unknown, android, ios, windows, linux, macOS }

extension OsTypeX on OsType {
  static OsType fromJson(String? value) {
    switch (value) {
      case 'Android': return OsType.android;
      case 'Ios':     return OsType.ios;
      case 'Windows': return OsType.windows;
      case 'Linux':   return OsType.linux;
      case 'MacOS':   return OsType.macOS;
      default:        return OsType.unknown;
    }
  }

  String toJson() {
    switch (this) {
      case OsType.android: return 'Android';
      case OsType.ios:     return 'Ios';
      case OsType.windows: return 'Windows';
      case OsType.linux:   return 'Linux';
      case OsType.macOS:   return 'MacOS';
      case OsType.unknown: return 'Unknown';
    }
  }
}

// --------------- Request ---------------

class RegisterDeviceRequest {
  final String pairingCode;
  final OsType osType;
  final int resolutionWidth;
  final int resolutionHeight;
  final int recommendedResolutionWidth;
  final int recommendedResolutionHeight;
  final int ramMb;
  final int storageMb;
  final int cpuCores;

  const RegisterDeviceRequest({
    required this.pairingCode,
    this.osType = OsType.unknown,
    this.resolutionWidth = 0,
    this.resolutionHeight = 0,
    this.recommendedResolutionWidth = 0,
    this.recommendedResolutionHeight = 0,
    this.ramMb = 0,
    this.storageMb = 0,
    this.cpuCores = 0,
  });

  Map<String, dynamic> toJson() => {
    'pairingCode':                 pairingCode,
    'osType':                      osType.toJson(),
    'resolutionWidth':             resolutionWidth,
    'resolutionHeight':            resolutionHeight,
    'recommendedResolutionWidth':  recommendedResolutionWidth,
    'recommendedResolutionHeight': recommendedResolutionHeight,
    'ramMb':                       ramMb,
    'storageMb':                   storageMb,
    'cpuCores':                    cpuCores,
  };
}
