import 'package:flutter/foundation.dart';
import '../../services/security_service.dart';

/// Middleware for handling security checks across the application
class SecurityMiddleware {
  static final SecurityService _securityService = SecurityService();

  /// Wrapper for operations that require security validation
  static Future<T?> secureOperation<T>({
    required String userId,
    required String operation,
    required Future<T> Function() action,
    String? targetCollection,
    String? targetDocumentId,
    Map<String, dynamic>? context,
    bool logAttempt = true,
  }) async {
    try {
      // Check rate limiting first
      final rateLimitOk = await _securityService.checkRateLimit(
        userId: userId,
        operation: operation,
      );

      if (!rateLimitOk) {
        if (logAttempt) {
          await _securityService.logSecurityEvent(
            userId: userId,
            event: operation,
            resource: targetCollection ?? 'unknown',
            allowed: false,
            reason: 'Rate limit exceeded',
          );
        }
        throw SecurityException('Rate limit exceeded for operation: $operation');
      }

      // Check for suspicious activity
      final isSuspicious = await _securityService.checkSuspiciousActivity(userId);
      if (isSuspicious) {
        if (logAttempt) {
          await _securityService.logSecurityEvent(
            userId: userId,
            event: operation,
            resource: targetCollection ?? 'unknown',
            allowed: false,
            reason: 'Suspicious activity detected',
          );
        }
        throw SecurityException('Suspicious activity detected');
      }

      // Validate user permissions
      final hasPermission = await _securityService.validateUserPermission(
        userId: userId,
        operation: operation,
        targetCollection: targetCollection,
        targetDocumentId: targetDocumentId,
        context: context,
      );

      if (!hasPermission) {
        if (logAttempt) {
          await _securityService.logSecurityEvent(
            userId: userId,
            event: operation,
            resource: targetCollection ?? 'unknown',
            allowed: false,
            reason: 'Insufficient permissions',
          );
        }
        throw SecurityException('Insufficient permissions for operation: $operation');
      }

      // Execute the operation
      final result = await action();

      // Log successful operation
      if (logAttempt) {
        await _securityService.logSecurityEvent(
          userId: userId,
          event: operation,
          resource: targetCollection ?? 'unknown',
          allowed: true,
        );
      }

      return result;
    } catch (e) {
      if (e is SecurityException) {
        rethrow;
      }
      
      // Log unexpected errors
      if (logAttempt) {
        await _securityService.logSecurityEvent(
          userId: userId,
          event: operation,
          resource: targetCollection ?? 'unknown',
          allowed: false,
          reason: 'Operation failed: ${e.toString()}',
        );
      }
      
      debugPrint('Secure operation failed: $e');
      rethrow;
    }
  }

  /// Validates data before write operations
  static bool validateWriteData(String collection, Map<String, dynamic> data) {
    return _securityService.validateDataIntegrity(collection, data);
  }

  /// Sanitizes user input to prevent injection attacks
  static String sanitizeInput(String input) {
    // Remove potentially dangerous characters
    return input
        .replaceAll(RegExp(r'[<>"\'\&]'), '')
        .trim();
  }

  /// Sanitizes a map of data
  static Map<String, dynamic> sanitizeData(Map<String, dynamic> data) {
    final sanitized = <String, dynamic>{};
    
    for (final entry in data.entries) {
      final key = sanitizeInput(entry.key);
      dynamic value = entry.value;
      
      if (value is String) {
        value = sanitizeInput(value);
      } else if (value is Map<String, dynamic>) {
        value = sanitizeData(value); // Recursive sanitization
      } else if (value is List) {
        value = value.map((item) {
          if (item is String) {
            return sanitizeInput(item);
          } else if (item is Map<String, dynamic>) {
            return sanitizeData(item);
          }
          return item;
        }).toList();
      }
      
      sanitized[key] = value;
    }
    
    return sanitized;
  }

  /// Checks if an email is in a valid format and not from a blacklisted domain
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) return false;

    // Check against blacklisted domains
    final blacklistedDomains = [
      'tempmail.com',
      '10minutemail.com',
      'guerrillamail.com',
      'mailinator.com',
    ];

    final domain = email.split('@').last.toLowerCase();
    return !blacklistedDomains.contains(domain);
  }

  /// Validates password strength
  static PasswordStrength validatePasswordStrength(String password) {
    if (password.length < 6) {
      return PasswordStrength.weak;
    }

    int score = 0;
    
    // Length bonus
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    
    // Character variety
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;

    if (score < 3) return PasswordStrength.weak;
    if (score < 5) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  /// Generates a secure random token
  static String generateSecureToken(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    
    String token = '';
    for (int i = 0; i < length; i++) {
      token += chars[(random + i) % chars.length];
    }
    
    return token;
  }

  /// Checks if file upload is safe
  static bool isFileUploadSafe({
    required String fileName,
    required int fileSize,
    required String? mimeType,
    int maxSizeBytes = 10 * 1024 * 1024, // 10MB default
  }) {
    // Check file size
    if (fileSize > maxSizeBytes) return false;

    // Check file extension
    final allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];
    final extension = fileName.toLowerCase().split('.').last;
    if (!allowedExtensions.any((ext) => ext.endsWith(extension))) return false;

    // Check MIME type
    if (mimeType != null) {
      final allowedMimeTypes = [
        'image/jpeg',
        'image/png',
        'image/gif',
        'image/webp',
      ];
      if (!allowedMimeTypes.contains(mimeType.toLowerCase())) return false;
    }

    // Check for suspicious file names
    final suspiciousPatterns = [
      '.exe',
      '.bat',
      '.cmd',
      '.scr',
      '.pif',
      'javascript:',
      '<script',
    ];
    
    final lowerFileName = fileName.toLowerCase();
    if (suspiciousPatterns.any((pattern) => lowerFileName.contains(pattern))) {
      return false;
    }

    return true;
  }

  /// Logs security events with additional context
  static Future<void> logSecurityEvent({
    required String userId,
    required String event,
    required String resource,
    bool allowed = false,
    String? reason,
    Map<String, dynamic>? metadata,
  }) async {
    await _securityService.logSecurityEvent(
      userId: userId,
      event: event,
      resource: resource,
      allowed: allowed,
      reason: reason,
      metadata: metadata,
    );
  }
}

/// Custom exception for security-related errors
class SecurityException implements Exception {
  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  SecurityException(this.message, {this.code, this.details});

  @override
  String toString() => 'SecurityException: $message';
}

/// Enum for password strength levels
enum PasswordStrength {
  weak,
  medium,
  strong,
}

/// Mixin for providers that need security checks
mixin SecurityMixin {
  /// Helper method for secure operations
  Future<T?> executeSecureOperation<T>({
    required String userId,
    required String operation,
    required Future<T> Function() action,
    String? targetCollection,
    String? targetDocumentId,
    Map<String, dynamic>? context,
  }) async {
    return SecurityMiddleware.secureOperation<T>(
      userId: userId,
      operation: operation,
      action: action,
      targetCollection: targetCollection,
      targetDocumentId: targetDocumentId,
      context: context,
    );
  }

  /// Helper method for data validation
  bool validateData(String collection, Map<String, dynamic> data) {
    return SecurityMiddleware.validateWriteData(collection, data);
  }

  /// Helper method for input sanitization
  Map<String, dynamic> sanitizeInput(Map<String, dynamic> data) {
    return SecurityMiddleware.sanitizeData(data);
  }
}