

import '../enams/content_type_enum.dart';
import '../enams/device_orientation_enum.dart';
import '../enams/player_family_enum.dart';
import '../enams/update_ring_enum.dart';

extension DeviceOrientationX on DeviceOrientation {
  static DeviceOrientation fromJson(String? value) {
    switch (value) {
      case 'Landscape':       return DeviceOrientation.landscape;
      case 'Portrait':        return DeviceOrientation.portrait;
      case 'LandscapeFlipped':return DeviceOrientation.landscapeFlipped;
      case 'PortraitFlipped': return DeviceOrientation.portraitFlipped;
      default:                return DeviceOrientation.none;
    }
  }
}



extension PlayerFamilyX on PlayerFamilyEnum {
  static PlayerFamilyEnum fromJson(String? value) {
    switch (value) {
      case 'FlutterStandard': return PlayerFamilyEnum.flutterStandard;
      default:                return PlayerFamilyEnum.unknown;
    }
  }
}


extension UpdateRingX on UpdateRingEnum {
  static UpdateRingEnum fromJson(String? value) {
    switch (value) {
      case 'Beta':  return UpdateRingEnum.beta;
      case 'Alpha': return UpdateRingEnum.alpha;
      default:      return UpdateRingEnum.stable;
    }
  }
}



extension ContentTypeX on ContentTypeEnum {
  static ContentTypeEnum fromJson(String? value) {
    switch (value) {
      case 'Image': return ContentTypeEnum.image;
      case 'Video': return ContentTypeEnum.video;
      case 'Url':   return ContentTypeEnum.url;
      case 'Html':  return ContentTypeEnum.html;
      case 'Ticker':return ContentTypeEnum.ticker;
      default:      return ContentTypeEnum.none;
    }
  }

  static ContentTypeEnum resolve(String? value, String? src) {
    final type = fromJson(value);
    if (type != ContentTypeEnum.none) return type;
    if (src == null) return ContentTypeEnum.none;

    if (src.contains('.mp4') || src.contains('.mov')) return ContentTypeEnum.video;
    if (src.contains('.png') || src.contains('.jpg')) return ContentTypeEnum.image;
    if (src.contains('.html'))                         return ContentTypeEnum.html;
    if (src.startsWith('http'))                        return ContentTypeEnum.url;

    return ContentTypeEnum.none; // текст
  }
}

// --------------- Root Response ---------------

class DeviceAssignmentResponse {
  final int errorCode;
  final String? message;
  final DeviceData? data;

  const DeviceAssignmentResponse({
    required this.errorCode,
    this.message,
    this.data,
  });

  factory DeviceAssignmentResponse.fromJson(Map<String, dynamic> json) {
    return DeviceAssignmentResponse(
      errorCode: json['errorCode'] as int? ?? 0,
      message:   json['message']   as String?,
      data: json['data'] != null
          ? DeviceData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

// --------------- Device Data ---------------

class DeviceData {
  final String? deviceKey;
  final String? deviceName;
  final DeviceOrientation orientation;
  final PlayerProfile? playerProfile;
  final List<Assignment> assignments;

  const DeviceData({
    this.deviceKey,
    this.deviceName,
    this.orientation = DeviceOrientation.none,
    this.playerProfile,
    this.assignments = const [],
  });

  factory DeviceData.fromJson(Map<String, dynamic> json) {
    return DeviceData(
      deviceKey:   json['deviceKey']  as String?,
      deviceName:  json['deviceName'] as String?,
      orientation: DeviceOrientationX.fromJson(json['orientation'] as String?),
      playerProfile: json['playerProfile'] != null
          ? PlayerProfile.fromJson(json['playerProfile'] as Map<String, dynamic>)
          : null,
      assignments: (json['assignments'] as List<dynamic>?)
          ?.map((e) => Assignment.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

// --------------- Player Profile ---------------

class PlayerProfile {
  final String? name;
  final PlayerFamilyEnum playerFamily;
  final bool autoStart;
  final int volume;
  final int screenRotation;
  final int cacheSizeMb;
  final int screenshotIntervalSec;
  final UpdateRingEnum updateRing;

  const PlayerProfile({
    this.name,
    this.playerFamily = PlayerFamilyEnum.flutterStandard,
    this.autoStart = true,
    this.volume = 0,
    this.screenRotation = 0,
    this.cacheSizeMb = 0,
    this.screenshotIntervalSec = 0,
    this.updateRing = UpdateRingEnum.stable,
  });

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      name:                 json['name']                 as String?,
      playerFamily:         PlayerFamilyX.fromJson(json['playerFamily'] as String?),
      autoStart:            json['autoStart']            as bool?   ?? true,
      volume:               json['volume']               as int?    ?? 0,
      screenRotation:       json['screenRotation']       as int?    ?? 0,
      cacheSizeMb:          json['cacheSizeMb']          as int?    ?? 0,
      screenshotIntervalSec:json['screenshotIntervalSec']as int?    ?? 0,
      updateRing:           UpdateRingX.fromJson(json['updateRing'] as String?),
    );
  }
}

// --------------- Assignment ---------------

class Assignment {
  final int? assignmentId;
  final String? name;
  final Layout? layout;
  /// Key = zone id, Value = list of bindings for that zone
  final Map<String, List<BindingEntry>> bindings;

  const Assignment({
    this.assignmentId,
    this.name,
    this.layout,
    this.bindings = const {},
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    final rawBindings = json['bindings'] as Map<String, dynamic>?;
    final parsedBindings = <String, List<BindingEntry>>{};

    if (rawBindings != null) {
      for (final entry in rawBindings.entries) {
        final list = entry.value as List<dynamic>?;
        parsedBindings[entry.key] = list
            ?.map((e) => BindingEntry.fromJson(e as Map<String, dynamic>))
            .toList() ??
            [];
      }
    }

    return Assignment(
      assignmentId: json['assignmentId'] as int?,
      name:         json['name']         as String?,
      layout: json['layout'] != null
          ? Layout.fromJson(json['layout'] as Map<String, dynamic>)
          : null,
      bindings: parsedBindings,
    );
  }
}

// --------------- Layout ---------------

class Layout {
  final String? id;
  final String? name;
  final DeviceOrientation orientation;
  final int width;
  final int height;
  final List<Zone> zones;

  const Layout({
    this.id,
    this.name,
    this.orientation = DeviceOrientation.none,
    this.width = 0,
    this.height = 0,
    this.zones = const [],
  });

  factory Layout.fromJson(Map<String, dynamic> json) {
    return Layout(
      id:          json['id']   as String?,
      name:        json['name'] as String?,
      orientation: DeviceOrientationX.fromJson(json['orientation'] as String?),
      width:       json['width']  as int? ?? 0,
      height:      json['height'] as int? ?? 0,
      zones: (json['zones'] as List<dynamic>?)
          ?.map((e) => Zone.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

// --------------- Zone ---------------

class Zone {
  final String? id;
  final String? widget;

  const Zone({this.id, this.widget});

  factory Zone.fromJson(Map<String, dynamic> json) {
    return Zone(
      id:     json['id']     as String?,
      widget: json['widget'] as String?,
    );
  }
}

// --------------- Binding Entry ---------------

class BindingEntry {
  final String? type;
  final int x;
  final int y;
  final int w;
  final int h;
  final String? name;
  final bool loop;
  final int priority;
  final DateTime? validFrom;
  final DateTime? validTo;
  final String? timeFrom;
  final String? timeTo;
  final int daysOfWeek;
  final ContentItem? fallback;
  final List<ContentItem> items;

  const BindingEntry({
    this.type,
    this.x = 0,
    this.y = 0,
    this.w = 0,
    this.h = 0,
    this.name,
    this.loop = true,
    this.priority = 0,
    this.validFrom,
    this.validTo,
    this.timeFrom,
    this.timeTo,
    this.daysOfWeek = 0,
    this.fallback,
    this.items = const [],
  });

  factory BindingEntry.fromJson(Map<String, dynamic> json) {
    return BindingEntry(
      type:       json['type'] as String?,
      x:          json['x']    as int? ?? 0,
      y:          json['y']    as int? ?? 0,
      w:          json['w']    as int? ?? 0,
      h:          json['h']    as int? ?? 0,
      name:       json['name'] as String?,
      loop:       json['loop']     as bool? ?? true,
      priority:   json['priority'] as int?  ?? 0,
      validFrom:  json['validFrom'] != null
          ? DateTime.tryParse(json['validFrom'] as String)
          : null,
      validTo:    json['validTo'] != null
          ? DateTime.tryParse(json['validTo'] as String)
          : null,
      timeFrom:   json['timeFrom'] as String?,
      timeTo:     json['timeTo']   as String?,
      daysOfWeek: json['daysOfWeek'] as int? ?? 0,
      fallback: json['fallback'] != null
          ? ContentItem.fromJson(json['fallback'] as Map<String, dynamic>)
          : null,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

// --------------- Content Item ---------------

class ContentItem {
  final int? contentId;
  final ContentTypeEnum type;
  final String? src;
  final int durationSec;
  final DateTime? updatedAt;

  const ContentItem({
    this.contentId,
    this.type = ContentTypeEnum.none,
    this.src,
    this.durationSec = 0,
    this.updatedAt,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      contentId:   json['contentId']  as int?,
      type: ContentTypeX.resolve(json['type'] as String?, json['src'] as String?),
      src:         json['src']         as String?,
      durationSec: json['durationSec'] as int? ?? 0,
      updatedAt:   json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}