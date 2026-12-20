import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../authentication/auth_provider.dart';

class StockTransferListScreen extends ConsumerStatefulWidget {
  const StockTransferListScreen({super.key});

  @override
  ConsumerState<StockTransferListScreen> createState() => _StockTransferListScreenState();
}

class _StockTransferListScreenState extends ConsumerState<StockTransferListScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/stock-transfer/transfers');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stock Transfer List')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const Center(child: Text('No stock transfers recorded.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (_, idx) {
                      final t = _items[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Remix.truck_line, color: AppColors.brandPrimary),
                          title: Text(t['transfer_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${t['source_branch_name']} → ${t['dest_branch_name']}'),
                          trailing: Text('Qty: ${t['total_qty']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class StockRequestsScreen extends ConsumerStatefulWidget {
  const StockRequestsScreen({super.key, this.approvalMode = false});

  final bool approvalMode;

  @override
  ConsumerState<StockRequestsScreen> createState() => _StockRequestsScreenState();
}

class _StockRequestsScreenState extends ConsumerState<StockRequestsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords(
            '/stock-transfer/requests',
            extraQuery: widget.approvalMode ? {'status': 'PENDING'} : null,
          );
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decide(int id, String decision) async {
    await ref.read(authProvider.notifier).repo.postAction(
      '/stock-transfer/requests/$id/decision',
      {'decision': decision},
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.approvalMode ? 'Stock Request Approval' : 'Stock Request List'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const Center(child: Text('No stock requests found.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (_, idx) {
                      final r = _items[idx];
                      final isPending = r['status'] == 'PENDING';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(r['request_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                                  Chip(label: Text(r['status']?.toString() ?? '', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                                ],
                              ),
                              Text('${r['source_branch_name']} → ${r['dest_branch_name']}', style: const TextStyle(fontSize: 12)),
                              Text('Requested Qty: ${r['total_qty']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              if (isPending) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _decide(r['id'] as int, 'REJECTED'),
                                        child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _decide(r['id'] as int, 'APPROVED'),
                                        child: const Text('Approve'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
