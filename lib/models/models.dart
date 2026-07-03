import 'package:flutter/material.dart';

/// Video content item model
class VideoItem {
  final int id;
  final String title;
  final String thumbnailUrl;
  final String youtubeVideoId;
  final String views;
  final String duration;
  final String channelName;
  final String description;
  final String uploadedAgo;

  const VideoItem({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    this.youtubeVideoId = '',
    required this.views,
    required this.duration,
    this.channelName = 'Raham TV',
    this.description = '',
    this.uploadedAgo = '',
  });
}

/// Playlist model
class PlaylistItem {
  final int id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoCount;
  final String totalDuration;
  final String youtubePlaylistId;
  final List<VideoItem> videos;

  const PlaylistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.videoCount,
    required this.totalDuration,
    this.youtubePlaylistId = '',
    required this.videos,
  });
}

/// Comment model
class VideoComment {
  final int id;
  final String username;
  final String text;
  final String timestamp;
  final String avatarUrl;
  final int likes;

  const VideoComment({
    required this.id,
    required this.username,
    required this.text,
    required this.timestamp,
    this.avatarUrl = '',
    this.likes = 0,
  });
}

/// Program/Series item model
class ProgramItem {
  final int id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String schedule;
  final bool featured;

  const ProgramItem({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.schedule,
    this.featured = false,
  });
}

/// Category navigation item
class CategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  const CategoryItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });
}

/// Donation campaign model
class DonationCampaign {
  final String title;
  final String imageUrl;
  final double raisedAmount;
  final double goalAmount;
  final int donorCount;

  const DonationCampaign({
    required this.title,
    required this.imageUrl,
    required this.raisedAmount,
    required this.goalAmount,
    required this.donorCount,
  });

  double get percentage => (raisedAmount / goalAmount).clamp(0, 1);
}

/// Important video category item
class VideoCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final int? videoCount;
  final bool highlighted;
  final bool spansFull;
  final int? playlistId;

  const VideoCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.videoCount,
    this.highlighted = false,
    this.spansFull = false,
    this.playlistId,
  });
}

/// Carousel item for featured content
class CarouselItem {
  final int id;
  final String imageUrl;
  final String category;
  final String title;
  final String description;

  const CarouselItem({
    required this.id,
    required this.imageUrl,
    required this.category,
    required this.title,
    required this.description,
  });
}
