import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'inventory_screen.dart';

/// Opens the dialog to record a new (or edit an existing) customer-requested item.
Future<void> showRequestedItemDialog(
  BuildContext context,
  AppState state, {
  String? initialName,
  Map<String, dynamic>? item,
}) async {
  final result = await showDialog<Map<String, String>>(
    context: context,
    builder: (_) => _RequestedItemDialog(
      initialName: initialName ?? '${item?['name'] ?? ''}',
      initialNotes: '${item?['notes'] ?? ''}',
      isEdit: item != null,
    ),
  );
  if (result == null || !context.mounted) return;
  await performAction(
    context,
    state,
    () async {
      if (item != null) {
        await state.updateRequestedItem('${item['id']}', {
          'name': result['name']!,
          'notes': result['notes'] ?? '',
        });
      } else {
        await state.addRequestedItem(
          name: result['name']!,
          notes: result['notes'],
        );
      }
    },
    success: item != null
        ? context.l10n.requestsUpdated
        : context.l10n.requestsSaved,
  );
}

/// Lists items customers asked for that were not in stock.
/// Both the shop owner and sales staff can add items and bump request counts;
/// the owner can refer to the list when adding or purchasing new products.
class RequestedItemsScreen extends StatefulWidget {
  const RequestedItemsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<RequestedItemsScreen> createState() => _RequestedItemsScreenState();
}

class _RequestedItemsScreenState extends State<RequestedItemsScreen> {
  String _filter = 'PENDING';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final isOwner = widget.state.isOwner;
        final myUserId = widget.state.currentUserId;
        final filtered = widget.state.requestedItems
            .whereType<Map>()
            .where((item) => _filter == 'ALL' || item['status'] == _filter)
            .toList();
        return Scaffold(
          appBar: AppBar(title: Text(l10n.requestsTitle)),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showRequestedItemDialog(context, widget.state),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.requestsAddButton),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.requestsSubtitle,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final entry in {
                          'PENDING': l10n.requestsFilterPending,
                          'PURCHASED': l10n.requestsFilterPurchased,
                          'ALL': l10n.requestsFilterAll,
                        }.entries)
                          ChoiceChip(
                            label: Text(entry.value),
                            selected: _filter == entry.key,
                            onSelected: (_) =>
                                setState(() => _filter = entry.key),
                            selectedColor: const Color(0xffdcefeb),
                            checkmarkColor: green,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: widget.state.refresh,
                  child: filtered.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 70),
                            EmptyState(
                              title: l10n.requestsEmptyTitle,
                              message: l10n.requestsEmptyMessage,
                              icon: Icons.playlist_add_check_rounded,
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = Map<String, dynamic>.from(
                              filtered[index],
                            );
                            final canEdit =
                                isOwner ||
                                (item['status'] == 'PENDING' &&
                                    myUserId != null &&
                                    item['createdById'] == myUserId);
                            return _RequestedItemCard(
                              item: item,
                              isOwner: isOwner,
                              canEdit: canEdit,
                              onAskAgain: () => performAction(
                                context,
                                widget.state,
                                () => widget.state.incrementRequestedItem(
                                  '${item['id']}',
                                ),
                                success: l10n.requestsAskAgainDone,
                              ),
                              onAddProduct: () {
                                if (widget.state.categories.isEmpty) {
                                  showMessage(
                                    context,
                                    l10n.inventoryNeedCategory,
                                    error: true,
                                  );
                                  return;
                                }
                                showProductFormSheet(
                                  context,
                                  widget.state,
                                  initialName: '${item['name']}',
                                  requestedItemId: '${item['id']}',
                                );
                              },
                              onSetStatus: (status) => performAction(
                                context,
                                widget.state,
                                () => widget.state.updateRequestedItem(
                                  '${item['id']}',
                                  {'status': status},
                                ),
                                success: l10n.requestsUpdated,
                              ),
                              onEdit: () => showRequestedItemDialog(
                                context,
                                widget.state,
                                item: item,
                              ),
                              onDelete: () => performAction(
                                context,
                                widget.state,
                                () => widget.state.deleteRequestedItem(
                                  '${item['id']}',
                                ),
                                success: l10n.requestsDeleted,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RequestedItemCard extends StatelessWidget {
  const _RequestedItemCard({
    required this.item,
    required this.isOwner,
    required this.canEdit,
    required this.onAskAgain,
    required this.onAddProduct,
    required this.onSetStatus,
    required this.onEdit,
    required this.onDelete,
  });

  final Map<String, dynamic> item;
  final bool isOwner;
  final bool canEdit;
  final VoidCallback onAskAgain;
  final VoidCallback onAddProduct;
  final ValueChanged<String> onSetStatus;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = '${item['status'] ?? 'PENDING'}';
    final pending = status == 'PENDING';
    final purchased = status == 'PURCHASED';
    final count = asNum(item['requestCount'], 1).toInt();
    final notes = '${item['notes'] ?? ''}'.trim();
    final person = '${item['requestedBy'] ?? ''}'.trim();
    final product = item['product'] as Map?;

    final (badgeBg, badgeColor, statusLabel) = switch (status) {
      'PURCHASED' => (
        const Color(0xffe9f4ec),
        green,
        l10n.requestsStatusPurchased,
      ),
      'DISMISSED' => (
        const Color(0xfff0f1ef),
        muted,
        l10n.requestsStatusDismissed,
      ),
      _ => (
        const Color(0xfffff3e2),
        const Color(0xffa25d0f),
        l10n.requestsStatusPending,
      ),
    };

    return SurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item['name']}',
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.requestsAskedBy(
                        person.isEmpty ? '—' : person,
                        dateLabel(item['createdAt']),
                      ),
                      style: const TextStyle(color: muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  statusLabel.toUpperCase(),
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .3,
                  ),
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(notes, style: const TextStyle(color: ink, fontSize: 13)),
          ],
          if (purchased && product != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded, size: 15, color: green),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    l10n.requestsLinkedProduct('${product['name']}'),
                    style: const TextStyle(
                      color: green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: 20, color: line),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xffeaf3f1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  l10n.requestsAskedCount(count),
                  style: const TextStyle(
                    color: green,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (pending)
                TextButton.icon(
                  onPressed: onAskAgain,
                  icon: const Icon(Icons.exposure_plus_1_rounded, size: 17),
                  label: Text(l10n.requestsAskAgain),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              if (isOwner && pending) ...[
                FilledButton.tonalIcon(
                  onPressed: onAddProduct,
                  icon: const Icon(Icons.add_box_outlined, size: 17),
                  label: Text(l10n.requestsAddProduct),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => onSetStatus('PURCHASED'),
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: Text(l10n.requestsMarkPurchased),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
              if (isOwner && !pending)
                TextButton.icon(
                  onPressed: () => onSetStatus('PENDING'),
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(l10n.requestsReopen),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              if (canEdit)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz_rounded, color: muted),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'dismiss') onSetStatus('DISMISSED');
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                    if (isOwner && pending)
                      PopupMenuItem(
                        value: 'dismiss',
                        child: Text(l10n.requestsDismiss),
                      ),
                    PopupMenuItem(value: 'delete', child: Text(l10n.remove)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestedItemDialog extends StatefulWidget {
  const _RequestedItemDialog({
    required this.initialName,
    required this.initialNotes,
    required this.isEdit,
  });

  final String initialName;
  final String initialNotes;
  final bool isEdit;

  @override
  State<_RequestedItemDialog> createState() => _RequestedItemDialogState();
}

class _RequestedItemDialogState extends State<_RequestedItemDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _notes = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.isEdit ? l10n.requestsEditDialogTitle : l10n.requestsDialogTitle,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.requestsNameLabel,
                hintText: l10n.requestsNameHint,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.inventoryRequired
                  : null,
            ),
            const SizedBox(height: 11),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.requestsNotesLabel,
                hintText: l10n.requestsNotesHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, {
              'name': _name.text.trim(),
              'notes': _notes.text.trim(),
            });
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
