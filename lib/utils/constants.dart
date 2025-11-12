import 'package:flutter/material.dart';

class AppConstants {
  // App information
  static const String appName = 'Hiking Tracker';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'hikes.db';
  static const int databaseVersion = 1;
  static const String hikesTable = 'hikes';

  // Hike fields
  static const String hikeId = 'id';
  static const String hikeName = 'name';
  static const String hikeLocation = 'location';
  static const String hikeDate = 'date';
  static const String hikeParking = 'parkingAvailable';
  static const String hikeLength = 'length';
  static const String hikeDifficulty = 'difficulty';
  static const String hikeDescription = 'description';
  static const String hikeImagePath = 'imagePath';
  static const String hikeWeatherCondition = 'weatherCondition';
  static const String hikeRecommendedGear = 'recommendedGear';

  // Difficulty levels
  static const List<String> difficultyLevels = ['Easy', 'Moderate', 'Hard'];

  // Default values
  static const double defaultLength = 5.0;
  static const String defaultDifficulty = 'Easy';
  static const bool defaultParkingAvailable = true;

  // UI constants
  static const double defaultPadding = 16.0;
  static const double cardMargin = 8.0;
  static const double borderRadius = 8.0;
  static const double avatarRadius = 30.0;

  // Colors
  static const Color primaryColor = Colors.brown;
  static const Color accentColor = Colors.amber;
  static const Color errorColor = Colors.red;
  static const Color successColor = Colors.green;

  // Route names
  static const String homeRoute = '/';
  static const String addHikeRoute = '/add_hike';
  static const String hikeListRoute = '/hike_list';
  static const String hikeDetailRoute = '/hike_detail';
  static const String editHikeRoute = '/edit_hike';

  // Image assets
  static const String defaultHikeImage = 'assets/images/default_hike.png';

  // Error messages
  static const String nameRequiredError = 'Please enter a name for the hike';
  static const String locationRequiredError = 'Please enter a location';
  static const String lengthRequiredError = 'Please enter the length of the hike';
  static const String lengthInvalidError = 'Please enter a valid number';
  static const String dateRequiredError = 'Please select a date';

  // Success messages
  static const String hikeAddedSuccess = 'Hike added successfully!';
  static const String hikeUpdatedSuccess = 'Hike updated successfully!';
  static const String hikeDeletedSuccess = 'Hike deleted successfully';
  static const String allHikesDeletedSuccess = 'All hikes deleted successfully';

  // Confirmation messages
  static const String deleteHikeConfirmation = 'Are you sure you want to delete this hike?';
  static const String deleteAllHikesConfirmation = 'Are you sure you want to delete all hikes? This action cannot be undone.';
}