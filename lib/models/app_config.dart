/// The admin-controlled app configuration returned by GET /api/v1/app.
library;

String? _s(dynamic v) => v == null ? null : '$v';

class SocialLinks {
  final String? twitter;
  final String? discord;
  final String? instagram;
  final String? youtube;

  const SocialLinks({this.twitter, this.discord, this.instagram, this.youtube});

  factory SocialLinks.fromJson(Map<String, dynamic> j) => SocialLinks(
        twitter: _s(j['twitter']),
        discord: _s(j['discord']),
        instagram: _s(j['instagram']),
        youtube: _s(j['youtube']),
      );
}

class AdImage {
  final String? name;
  final String? imageUrl;
  final String? linkUrl;
  final int? priority;

  const AdImage({this.name, this.imageUrl, this.linkUrl, this.priority});

  factory AdImage.fromJson(Map<String, dynamic> j) => AdImage(
        name: _s(j['name']),
        imageUrl: _s(j['image_url']),
        linkUrl: _s(j['link_url']),
        priority: j['priority'] is num ? (j['priority'] as num).toInt() : null,
      );
}

class AppConfig {
  final String name;
  final String? tagline;
  final String? description;
  final String logoText;
  final String? url;
  final String defaultTheme;
  final String? announcement;
  final bool announcementEnabled;
  final SocialLinks social;
  final String? copyright;
  final bool adsEnabled;
  final int adFrequency;
  final Map<String, List<AdImage>> adPlacements;

  const AppConfig({
    this.name = 'OTAKUDESK',
    this.tagline,
    this.description,
    this.logoText = 'OTAKUDESK',
    this.url,
    this.defaultTheme = 'dark',
    this.announcement,
    this.announcementEnabled = false,
    this.social = const SocialLinks(),
    this.copyright,
    this.adsEnabled = false,
    this.adFrequency = 0,
    this.adPlacements = const {},
  });

  factory AppConfig.fromJson(Map<String, dynamic> j) {
    final social = j['social'];
    final monetization = j['monetization'];
    final ads = j['ads'];
    final placements = <String, List<AdImage>>{};
    if (ads is Map && ads['placements'] is Map) {
      (ads['placements'] as Map).forEach((key, value) {
        if (value is List) {
          placements['$key'] = value
              .whereType<Map>()
              .map((e) => AdImage.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      });
    }
    return AppConfig(
      name: _s(j['name']) ?? 'OTAKUDESK',
      tagline: _s(j['tagline']),
      description: _s(j['description']),
      logoText: _s(j['logo_text']) ?? 'OTAKUDESK',
      url: _s(j['url']),
      defaultTheme: _s(j['default_theme']) == 'light' ? 'light' : 'dark',
      announcement: _s(j['announcement']),
      announcementEnabled: j['announcement_enabled'] == true,
      social: social is Map ? SocialLinks.fromJson(Map<String, dynamic>.from(social)) : const SocialLinks(),
      copyright: _s(j['copyright']),
      adsEnabled: (monetization is Map ? monetization['enabled'] == true : false) || (ads is Map ? ads['enabled'] == true : false),
      adFrequency: monetization is Map && monetization['frequency'] is num ? (monetization['frequency'] as num).toInt() : 0,
      adPlacements: placements,
    );
  }
}
