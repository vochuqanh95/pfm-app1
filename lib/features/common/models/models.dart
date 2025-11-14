import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _fromTimestamp(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

Timestamp? _toTimestamp(DateTime? value) {
  if (value == null) {
    return null;
  }
  return Timestamp.fromDate(value);
}

double? _toDouble(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}

class AppUser {
  const AppUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.currency,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      userId: map['user_id'] as String,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      currency: map['currency'] as String? ?? 'USD',
      language: map['language'] as String? ?? 'en',
      createdAt: _fromTimestamp(map['created_at']) ?? DateTime.now(),
      updatedAt: _fromTimestamp(map['updated_at']) ?? DateTime.now(),
    );
  }

  final String userId;
  final String name;
  final String email;
  final String currency;
  final String language;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'currency': currency,
      'language': language,
      'created_at': _toTimestamp(createdAt),
      'updated_at': _toTimestamp(updatedAt),
    };
  }
}

class FamilyGroup {
  const FamilyGroup({
    required this.groupId,
    required this.name,
    required this.ownerUserId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FamilyGroup.fromMap(Map<String, dynamic> map) {
    return FamilyGroup(
      groupId: map['group_id'] as String,
      name: map['name'] as String? ?? '',
      ownerUserId: map['owner_user_id'] as String,
      createdAt: _fromTimestamp(map['created_at']) ?? DateTime.now(),
      updatedAt: _fromTimestamp(map['updated_at']) ?? DateTime.now(),
    );
  }

  final String groupId;
  final String name;
  final String ownerUserId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'group_id': groupId,
      'name': name,
      'owner_user_id': ownerUserId,
      'created_at': _toTimestamp(createdAt),
      'updated_at': _toTimestamp(updatedAt),
    };
  }
}

class Role {
  const Role({
    required this.roleId,
    required this.roleName,
    this.description,
  });

  factory Role.fromMap(Map<String, dynamic> map) {
    return Role(
      roleId: map['role_id'] as String,
      roleName: map['role_name'] as String? ?? '',
      description: map['description'] as String?,
    );
  }

  final String roleId;
  final String roleName;
  final String? description;

  Map<String, dynamic> toMap() {
    return {
      'role_id': roleId,
      'role_name': roleName,
      'description': description,
    };
  }
}

class Permission {
  const Permission({
    required this.permissionId,
    required this.permissionName,
    this.description,
  });

  factory Permission.fromMap(Map<String, dynamic> map) {
    return Permission(
      permissionId: map['perm_id'] as String,
      permissionName: map['perm_name'] as String? ?? '',
      description: map['description'] as String?,
    );
  }

  final String permissionId;
  final String permissionName;
  final String? description;

  Map<String, dynamic> toMap() {
    return {
      'perm_id': permissionId,
      'perm_name': permissionName,
      'description': description,
    };
  }
}

class RolePermission {
  const RolePermission({
    required this.roleId,
    required this.permissionId,
  });

  factory RolePermission.fromMap(Map<String, dynamic> map) {
    return RolePermission(
      roleId: map['role_id'] as String,
      permissionId: map['perm_id'] as String,
    );
  }

  final String roleId;
  final String permissionId;

  Map<String, dynamic> toMap() {
    return {
      'role_id': roleId,
      'perm_id': permissionId,
    };
  }
}

class UserRole {
  const UserRole({
    required this.userId,
    required this.roleId,
    this.groupId,
  });

  factory UserRole.fromMap(Map<String, dynamic> map) {
    return UserRole(
      userId: map['user_id'] as String,
      roleId: map['role_id'] as String,
      groupId: map['group_id'] as String?,
    );
  }

  final String userId;
  final String roleId;
  final String? groupId;

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'role_id': roleId,
      'group_id': groupId,
    };
  }
}

class Wallet {
  const Wallet({
    required this.walletId,
    required this.userId,
    required this.groupId,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    required this.balance,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      walletId: map['wallet_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      name: map['name'] as String? ?? '',
      type: map['type'] as String? ?? 'cash',
      currency: map['currency'] as String? ?? 'USD',
      openingBalance: _toDouble(map['opening_balance']) ?? 0,
      balance: _toDouble(map['balance']) ?? 0,
      archived: map['archived'] as bool? ?? false,
      createdAt: _fromTimestamp(map['created_at']) ?? DateTime.now(),
      updatedAt: _fromTimestamp(map['updated_at']) ?? DateTime.now(),
    );
  }

  final String walletId;
  final String? userId;
  final String? groupId;
  final String name;
  final String type;
  final String currency;
  final double openingBalance;
  final double balance;
  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'wallet_id': walletId,
      'user_id': userId,
      'group_id': groupId,
      'name': name,
      'type': type,
      'currency': currency,
      'opening_balance': openingBalance,
      'balance': balance,
      'archived': archived,
      'created_at': _toTimestamp(createdAt),
      'updated_at': _toTimestamp(updatedAt),
    };
  }
}

class Category {
  const Category({
    required this.categoryId,
    required this.userId,
    required this.groupId,
    required this.name,
    required this.type,
    required this.parentId,
    required this.isSystem,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      categoryId: map['category_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      name: map['name'] as String? ?? '',
      type: map['type'] as String? ?? 'expense',
      parentId: map['parent_id'] as String?,
      isSystem: map['is_system'] as bool? ?? false,
    );
  }

  final String categoryId;
  final String? userId;
  final String? groupId;
  final String name;
  final String type;
  final String? parentId;
  final bool isSystem;

  Map<String, dynamic> toMap() {
    return {
      'category_id': categoryId,
      'user_id': userId,
      'group_id': groupId,
      'name': name,
      'type': type,
      'parent_id': parentId,
      'is_system': isSystem,
    };
  }
}

class RecurringRule {
  const RecurringRule({
    required this.recurringRuleId,
    required this.ownerUserId,
    required this.groupId,
    required this.entityType,
    required this.frequency,
    required this.interval,
    required this.byDay,
    required this.startDate,
    required this.endDate,
    required this.active,
    required this.nextRunAt,
  });

  factory RecurringRule.fromMap(Map<String, dynamic> map) {
    return RecurringRule(
      recurringRuleId: map['recurring_rule_id'] as String,
      ownerUserId: map['owner_user_id'] as String?,
      groupId: map['group_id'] as String?,
      entityType: map['entity_type'] as String? ?? 'transaction',
      frequency: map['frequency'] as String? ?? 'monthly',
      interval: (map['interval'] as num?)?.toInt() ?? 1,
      byDay: map['by_day'] as String?,
      startDate: _fromTimestamp(map['start_date']) ?? DateTime.now(),
      endDate: _fromTimestamp(map['end_date']),
      active: map['active'] as bool? ?? true,
      nextRunAt: _fromTimestamp(map['next_run_at']),
    );
  }

  final String recurringRuleId;
  final String? ownerUserId;
  final String? groupId;
  final String entityType;
  final String frequency;
  final int interval;
  final String? byDay;
  final DateTime startDate;
  final DateTime? endDate;
  final bool active;
  final DateTime? nextRunAt;

  Map<String, dynamic> toMap() {
    return {
      'recurring_rule_id': recurringRuleId,
      'owner_user_id': ownerUserId,
      'group_id': groupId,
      'entity_type': entityType,
      'frequency': frequency,
      'interval': interval,
      'by_day': byDay,
      'start_date': _toTimestamp(startDate),
      'end_date': _toTimestamp(endDate),
      'active': active,
      'next_run_at': _toTimestamp(nextRunAt),
    };
  }
}

class TransactionModel {
  const TransactionModel({
    required this.transactionId,
    required this.userId,
    required this.groupId,
    required this.categoryId,
    required this.walletId,
    required this.fromWalletId,
    required this.toWalletId,
    required this.amount,
    required this.currency,
    required this.fxRate,
    required this.type,
    required this.note,
    required this.date,
    required this.imageUrl,
    required this.recurringRuleId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      transactionId: map['transaction_id'] as String,
      userId: map['user_id'] as String,
      groupId: map['group_id'] as String?,
      categoryId: map['category_id'] as String,
      walletId: map['wallet_id'] as String,
      fromWalletId: map['from_wallet_id'] as String?,
      toWalletId: map['to_wallet_id'] as String?,
      amount: _toDouble(map['amount']) ?? 0,
      currency: map['currency'] as String? ?? 'USD',
      fxRate: _toDouble(map['fx_rate']),
      type: map['type'] as String? ?? 'expense',
      note: map['note'] as String?,
      date: _fromTimestamp(map['date']) ?? DateTime.now(),
      imageUrl: map['image_url'] as String?,
      recurringRuleId: map['recurring_rule_id'] as String?,
      createdAt: _fromTimestamp(map['created_at']) ?? DateTime.now(),
      updatedAt: _fromTimestamp(map['updated_at']) ?? DateTime.now(),
    );
  }

  final String transactionId;
  final String userId;
  final String? groupId;
  final String categoryId;
  final String walletId;
  final String? fromWalletId;
  final String? toWalletId;
  final double amount;
  final String currency;
  final double? fxRate;
  final String type;
  final String? note;
  final DateTime date;
  final String? imageUrl;
  final String? recurringRuleId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'transaction_id': transactionId,
      'user_id': userId,
      'group_id': groupId,
      'category_id': categoryId,
      'wallet_id': walletId,
      'from_wallet_id': fromWalletId,
      'to_wallet_id': toWalletId,
      'amount': amount,
      'currency': currency,
      'fx_rate': fxRate,
      'type': type,
      'note': note,
      'date': _toTimestamp(date),
      'image_url': imageUrl,
      'recurring_rule_id': recurringRuleId,
      'created_at': _toTimestamp(createdAt),
      'updated_at': _toTimestamp(updatedAt),
    };
  }
}

class Attachment {
  const Attachment({
    required this.attachmentId,
    required this.entityType,
    required this.entityId,
    required this.url,
    required this.ocrText,
    required this.createdAt,
  });

  factory Attachment.fromMap(Map<String, dynamic> map) {
    return Attachment(
      attachmentId: map['attachment_id'] as String,
      entityType: map['entity_type'] as String? ?? 'transaction',
      entityId: map['entity_id'] as String? ?? '',
      url: map['url'] as String? ?? '',
      ocrText: map['ocr_text'] as String?,
      createdAt: _fromTimestamp(map['created_at']) ?? DateTime.now(),
    );
  }

  final String attachmentId;
  final String entityType;
  final String entityId;
  final String url;
  final String? ocrText;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'attachment_id': attachmentId,
      'entity_type': entityType,
      'entity_id': entityId,
      'url': url,
      'ocr_text': ocrText,
      'created_at': _toTimestamp(createdAt),
    };
  }
}

class Budget {
  const Budget({
    required this.budgetId,
    required this.userId,
    required this.groupId,
    required this.categoryId,
    required this.amount,
    required this.startDate,
    required this.endDate,
    required this.alertThreshold,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      budgetId: map['budget_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      categoryId: map['category_id'] as String,
      amount: _toDouble(map['amount']) ?? 0,
      startDate: _fromTimestamp(map['start_date']) ?? DateTime.now(),
      endDate: _fromTimestamp(map['end_date']) ?? DateTime.now(),
      alertThreshold: _toDouble(map['alert_threshold']),
    );
  }

  final String budgetId;
  final String? userId;
  final String? groupId;
  final String categoryId;
  final double amount;
  final DateTime startDate;
  final DateTime endDate;
  final double? alertThreshold;

  Map<String, dynamic> toMap() {
    return {
      'budget_id': budgetId,
      'user_id': userId,
      'group_id': groupId,
      'category_id': categoryId,
      'amount': amount,
      'start_date': _toTimestamp(startDate),
      'end_date': _toTimestamp(endDate),
      'alert_threshold': alertThreshold,
    };
  }
}

class Goal {
  const Goal({
    required this.goalId,
    required this.userId,
    required this.groupId,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.deadline,
  });

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      goalId: map['goal_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      name: map['name'] as String? ?? '',
      targetAmount: _toDouble(map['target_amount']) ?? 0,
      savedAmount: _toDouble(map['saved_amount']) ?? 0,
      deadline: _fromTimestamp(map['deadline']) ?? DateTime.now(),
    );
  }

  final String goalId;
  final String? userId;
  final String? groupId;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final DateTime deadline;

  Map<String, dynamic> toMap() {
    return {
      'goal_id': goalId,
      'user_id': userId,
      'group_id': groupId,
      'name': name,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      'deadline': _toTimestamp(deadline),
    };
  }
}

class GoalContribution {
  const GoalContribution({
    required this.contributionId,
    required this.goalId,
    required this.walletId,
    required this.amount,
    required this.contributedAt,
    required this.note,
  });

  factory GoalContribution.fromMap(Map<String, dynamic> map) {
    return GoalContribution(
      contributionId: map['contrib_id'] as String,
      goalId: map['goal_id'] as String,
      walletId: map['wallet_id'] as String,
      amount: _toDouble(map['amount']) ?? 0,
      contributedAt: _fromTimestamp(map['contributed_at']) ?? DateTime.now(),
      note: map['note'] as String?,
    );
  }

  final String contributionId;
  final String goalId;
  final String walletId;
  final double amount;
  final DateTime contributedAt;
  final String? note;

  Map<String, dynamic> toMap() {
    return {
      'contrib_id': contributionId,
      'goal_id': goalId,
      'wallet_id': walletId,
      'amount': amount,
      'contributed_at': _toTimestamp(contributedAt),
      'note': note,
    };
  }
}

class Bill {
  const Bill({
    required this.billId,
    required this.userId,
    required this.groupId,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.recurringRuleId,
  });

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      billId: map['bill_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      name: map['name'] as String? ?? '',
      amount: _toDouble(map['amount']) ?? 0,
      dueDate: _fromTimestamp(map['due_date']) ?? DateTime.now(),
      status: map['status'] as String? ?? 'unpaid',
      recurringRuleId: map['recurring_rule_id'] as String?,
    );
  }

  final String billId;
  final String? userId;
  final String? groupId;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String status;
  final String? recurringRuleId;

  Map<String, dynamic> toMap() {
    return {
      'bill_id': billId,
      'user_id': userId,
      'group_id': groupId,
      'name': name,
      'amount': amount,
      'due_date': _toTimestamp(dueDate),
      'status': status,
      'recurring_rule_id': recurringRuleId,
    };
  }
}

class Debt {
  const Debt({
    required this.debtId,
    required this.userId,
    required this.groupId,
    required this.name,
    required this.amount,
    required this.interestRate,
    required this.dueDate,
  });

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      debtId: map['debt_id'] as String,
      userId: map['user_id'] as String?,
      groupId: map['group_id'] as String?,
      name: map['name'] as String? ?? '',
      amount: _toDouble(map['amount']) ?? 0,
      interestRate: _toDouble(map['interest_rate']) ?? 0,
      dueDate: _fromTimestamp(map['due_date']) ?? DateTime.now(),
    );
  }

  final String debtId;
  final String? userId;
  final String? groupId;
  final String name;
  final double amount;
  final double interestRate;
  final DateTime dueDate;

  Map<String, dynamic> toMap() {
    return {
      'debt_id': debtId,
      'user_id': userId,
      'group_id': groupId,
      'name': name,
      'amount': amount,
      'interest_rate': interestRate,
      'due_date': _toTimestamp(dueDate),
    };
  }
}

class DebtPayment {
  const DebtPayment({
    required this.paymentId,
    required this.debtId,
    required this.walletId,
    required this.amount,
    required this.paidAt,
    required this.note,
  });

  factory DebtPayment.fromMap(Map<String, dynamic> map) {
    return DebtPayment(
      paymentId: map['payment_id'] as String,
      debtId: map['debt_id'] as String,
      walletId: map['wallet_id'] as String,
      amount: _toDouble(map['amount']) ?? 0,
      paidAt: _fromTimestamp(map['paid_at']) ?? DateTime.now(),
      note: map['note'] as String?,
    );
  }

  final String paymentId;
  final String debtId;
  final String walletId;
  final double amount;
  final DateTime paidAt;
  final String? note;

  Map<String, dynamic> toMap() {
    return {
      'payment_id': paymentId,
      'debt_id': debtId,
      'wallet_id': walletId,
      'amount': amount,
      'paid_at': _toTimestamp(paidAt),
      'note': note,
    };
  }
}

class NotificationMessage {
  const NotificationMessage({
    required this.notificationId,
    required this.userId,
    required this.type,
    required this.message,
    required this.readStatus,
    required this.sentAt,
  });

  factory NotificationMessage.fromMap(Map<String, dynamic> map) {
    return NotificationMessage(
      notificationId: map['noti_id'] as String,
      userId: map['user_id'] as String,
      type: map['type'] as String? ?? '',
      message: map['message'] as String? ?? '',
      readStatus: map['read_status'] as bool? ?? false,
      sentAt: _fromTimestamp(map['sent_at']) ?? DateTime.now(),
    );
  }

  final String notificationId;
  final String userId;
  final String type;
  final String message;
  final bool readStatus;
  final DateTime sentAt;

  Map<String, dynamic> toMap() {
    return {
      'noti_id': notificationId,
      'user_id': userId,
      'type': type,
      'message': message,
      'read_status': readStatus,
      'sent_at': _toTimestamp(sentAt),
    };
  }
}
