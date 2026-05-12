import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_byte/services/local_notification_service.dart';


/// Task name constant – must match the case in [callbackDispatcher].
const String kExpiringFoodTaskName = 'expiring_food_notification';

/// Fetches the **3 soonest-to-expire** food items from Firestore for the
/// currently signed-in user and fires a single local notification that lists
/// each item and how many days remain until its expiry date.
///
/// Returns `true` on success and `false` if an error occurs (so
/// [callbackDispatcher] can decide whether to retry the task).
///
/// This function is intentionally a top-level function so that it can be
/// called directly from the isolate-safe [callbackDispatcher] in
/// `background_service.dart`.



Future<bool> notifyExpiringFoods({
  FirebaseAuth? auth,
  FirebaseFirestore? firestore,
  LocalNotificationService? notificationService,
}) async {
  final resolvedAuth = auth ?? FirebaseAuth.instance;
  final resolvedFirestore = firestore ?? FirebaseFirestore.instance;
  final resolvedNotification = notificationService ?? LocalNotificationService();

  try {
    final uid = resolvedAuth.currentUser?.uid;
    if (uid == null) {
      print('⚠️ notifyExpiringFoods: no signed-in user, skipping.');
      return true;
    }

    final today = DateTime.now();

    // ── 1. Fetch all foods for the current user ──────────────────────────────
    final snapshot = await resolvedFirestore
        .collection('users')
        .doc(uid)
        .collection('foods')
        .get();

    if (snapshot.docs.isEmpty) {
      print('ℹ️ notifyExpiringFoods: pantry is empty.');
      return true;
    }

    // ── 2. Parse expiry dates and GROUP them by name and daysLeft ────────────
    // We use a Map to group items that have the exact same name and expiration.
    final Map<String, _FoodGroup> groupedItems = {};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final rawExpiry = data['expiryDate'] as String?;
      final name = (data['name'] ?? data['genericName'] ?? 'Unknown food') as String;
      
      // If your DB uses a quantity field, we grab it. Otherwise, default to 1.
      final int quantity = (data['quantity'] as num?)?.toInt() ?? 1;

      if (rawExpiry == null || rawExpiry.isEmpty) continue;

      final expiry = _parseExpiryDate(rawExpiry);
      if (expiry == null) continue;

      // Number of full days until expiry
      final daysLeft = expiry.difference(DateTime(today.year, today.month, today.day)).inDays;

      // Create a unique key for grouping (e.g., "Apple_2")
      final groupKey = '${name}_$daysLeft';

      if (groupedItems.containsKey(groupKey)) {
        // If the group exists, just add the quantity!
        groupedItems[groupKey]!.count += quantity;
      } else {
        // Otherwise, create a new group
        groupedItems[groupKey] = _FoodGroup(
          name: name,
          daysLeft: daysLeft,
          count: quantity,
        );
      }
    }

    if (groupedItems.isEmpty) {
      print('ℹ️ notifyExpiringFoods: no items with a valid expiry date.');
      return true;
    }

    // ── 3. Sort ascending (soonest first) and take the top 7 ─────────────────
    // Convert the Map values back to a list so we can sort them
    final sortedGroups = groupedItems.values.toList();
    sortedGroups.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    
    // Grab the top 7 groups
    final top7 = sortedGroups.take(7).toList();

    // ── 4. Build notification body ───────────────────────────────────────────
    final bodyLines = top7.map((group) {
      // Only show the "3x" prefix if there is more than 1 item
      final prefix = group.count > 1 ? '${group.count}x ' : '';
      
      if (group.daysLeft < 0) {
        return '• $prefix${group.name}: expired ${group.daysLeft.abs()} day(s) ago';
      } else if (group.daysLeft == 0) {
        return '• $prefix${group.name}: expires today!';
      } else if (group.daysLeft == 1) {
        return '• $prefix${group.name}: expires tomorrow!';
      } else {
        return '• $prefix${group.name}: expires in ${group.daysLeft} days';
      }
    }).join('\n');

    // ── 5. Fire the notification ─────────────────────────────────────────────
    
    // We use a cleaner shortBody for the collapsed state, 
    // and the full 7-line list for the expandedBody.
    final shortBody = top7.length == 1 
        ? bodyLines 
        : 'You have ${top7.length} items expiring soon. Expand to see list!';

    await resolvedNotification.showExpandedNotification(
      id: 1001,
      title: '🍎 Items expiring soon!',
      shortBody: shortBody,
      expandedBody: bodyLines,
      summaryText: 'Smart Byte Pantry',
      payload: 'expiring_food',
    );

    print('✅ notifyExpiringFoods: notification sent for ${top7.length} group(s).');
    return true;
  } catch (e, st) {
    print('❌ notifyExpiringFoods error: $e\n$st');
    return false;
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _FoodGroup {
  final String name;
  final int daysLeft;
  int count;

  _FoodGroup({
    required this.name,
    required this.daysLeft,
    required this.count,
  });
}

class _FoodExpiry {
  const _FoodExpiry({required this.name, required this.daysLeft});
  final String name;
  final int daysLeft;
}

/// Tries to parse common date formats stored in Firestore:
/// `yyyy-MM-dd`, `dd/MM/yyyy`, `MM/dd/yyyy`.
DateTime? _parseExpiryDate(String raw) {
  final clean = raw.trim();

  // yyyy-MM-dd
  final iso = DateTime.tryParse(clean);
  if (iso != null) return iso;

  // dd/MM/yyyy  or  MM/dd/yyyy
  final parts = clean.split('/');
  if (parts.length == 3) {
    // Try dd/MM/yyyy first (European-style, common in PT)
    final ddMMyyyy = DateTime.tryParse('${parts[2]}-${parts[1]}-${parts[0]}');
    if (ddMMyyyy != null) return ddMMyyyy;

    // Fallback: MM/dd/yyyy
    final MMddyyyy = DateTime.tryParse('${parts[2]}-${parts[0]}-${parts[1]}');
    if (MMddyyyy != null) return MMddyyyy;
  }

  return null;
}
