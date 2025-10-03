// lib/src/repositories/hive_boxes.dart
import 'package:hive/hive.dart';

class HiveBoxes {
  static const habits = 'habits'; // Map id->Map
  static const completion = 'completion'; // key "${habitId}|yyyy-MM-dd" -> Map
  static const moods = 'moods'; // key "yyyy-MM-dd" -> Map
  static const settings = 'settings'; // single "settings" -> Map

  static Future<void> init() async {
    await Hive.openBox<Map>(habits);
    await Hive.openBox<Map>(completion);
    await Hive.openBox<Map>(moods);
    await Hive.openBox<Map>(settings);
  }

  static Box<Map> habitsBox() => Hive.box<Map>(habits);
  static Box<Map> completionBox() => Hive.box<Map>(completion);
  static Box<Map> moodsBox() => Hive.box<Map>(moods);
  static Box<Map> settingsBox() => Hive.box<Map>(settings);
}