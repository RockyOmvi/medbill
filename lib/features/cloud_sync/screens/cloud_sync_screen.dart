import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/services/cloud_sync_service.dart';

class CloudSyncScreen extends ConsumerStatefulWidget {
  const CloudSyncScreen({super.key});

  @override
  ConsumerState<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends ConsumerState<CloudSyncScreen> {
  bool _isSyncing = false;
  bool _isExporting = false;
  String? _accessToken;
  List<Map<String, dynamic>> _backups = [];

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    try {
      final backups = await ref.read(cloudSyncServiceProvider).listBackups();
      setState(() {
        _backups = backups;
      });
    } catch (e) {
      _showError('Failed to load backups: $e');
    }
  }

  Future<void> _createBackup() async {
    setState(() => _isSyncing = true);
    try {
      await ref.read(cloudSyncServiceProvider).backupDatabase();
      await _loadBackups();
      _showSuccess('Backup created successfully');
    } catch (e) {
      _showError('Backup failed: $e');
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _restoreBackup(String backupId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Restore'),
        content: const Text(
          'This will replace your current database with the selected backup. '
          'This action cannot be undone. Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSyncing = true);
    try {
      await ref.read(cloudSyncServiceProvider).restoreFromBackup(backupId);
      _showSuccess('Restore completed successfully');
    } catch (e) {
      _showError('Restore failed: $e');
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _exportToExcel() async {
    setState(() => _isExporting = true);
    try {
      final file = await ref.read(cloudSyncServiceProvider).exportToExcel();
      await Share.shareXFiles([XFile(file.path)]);
      _showSuccess('Export completed successfully');
    } catch (e) {
      _showError('Export failed: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _generateAccessToken() async {
    try {
      final token = await ref.read(cloudSyncServiceProvider).generateAccessToken();
      setState(() => _accessToken = token);
      _showSuccess('Access token generated successfully');
    } catch (e) {
      _showError('Token generation failed: $e');
    }
  }

  Future<void> _revokeAccessToken() async {
    if (_accessToken == null) return;

    try {
      await ref.read(cloudSyncServiceProvider).revokeAccessToken(_accessToken!);
      setState(() => _accessToken = null);
      _showSuccess('Access token revoked successfully');
    } catch (e) {
      _showError('Token revocation failed: $e');
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Sync'),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Backup & Restore', style: theme.titleMedium),
                      const SizedBox(height: AppTheme.spacing16),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Create Backup',
                              onPressed: _isSyncing ? null : _createBackup,
                              isLoading: _isSyncing,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing16),
                          Expanded(
                            child: AppButton(
                              label: 'Export to Excel',
                              onPressed: _isExporting ? null : _exportToExcel,
                              isLoading: _isExporting,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Access Token', style: theme.titleMedium),
                      const SizedBox(height: AppTheme.spacing16),
                      if (_accessToken != null) ...[
                        SelectableText(
                          _accessToken!,
                          style: theme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: _accessToken == null
                                  ? 'Generate Token'
                                  : 'Revoke Token',
                              onPressed: _accessToken == null
                                  ? _generateAccessToken
                                  : _revokeAccessToken,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              if (_backups.isNotEmpty) ...[
                Text('Backup History', style: theme.titleMedium),
                const SizedBox(height: AppTheme.spacing16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _backups.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppTheme.spacing8),
                  itemBuilder: (context, index) {
                    final backup = _backups[index];
                    final timestamp = backup['timestamp'] as DateTime;
                    final size = backup['size'] as int;
                    final sizeInMb = (size / (1024 * 1024)).toStringAsFixed(2);

                    return Card(
                      child: ListTile(
                        title: Text(
                          timestamp.toLocal().toString(),
                          style: theme.titleSmall,
                        ),
                        subtitle: Text('Size: $sizeInMb MB'),
                        trailing: IconButton(
                          icon: const Icon(Icons.restore),
                          onPressed: _isSyncing
                              ? null
                              : () => _restoreBackup(backup['id']),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          if (_isSyncing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}