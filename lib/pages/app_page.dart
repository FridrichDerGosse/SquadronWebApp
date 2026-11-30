import 'package:material_ui/material_ui.dart';
import 'dart:math' as math;
import 'dart:async';

import 'package:squadron_web_app/misc/auth_session.dart';
import 'package:squadron_web_app/misc/constants.dart';
import 'package:squadron_web_app/http_helper.dart';
import 'status_display.dart';
import 'status_widget.dart';


typedef JsonMap = Map<String, dynamic>;


class StatusOption {
  final int value;
  final String label;

  StatusOption({
    required this.value,
    String? label,
  }) : label = label ?? '$value - ${statusLabel(value)}';
}


class AppPage extends StatefulWidget
{
  const AppPage({super.key});

  @override
  State<AppPage> createState() => _AppPage();
}

class _AppPage extends State<AppPage>
{
  late Future<List<JsonMap>> _itemsFuture;
  List<JsonMap> _items = [];
  bool _isSeeded = false;

  StreamSubscription? _eventStream;
  String? _streamError;
  String? _latestEventType;
  dynamic _latestEventData;


  int _selectedStatus = 1;
  final List<StatusOption> _statusOptions = [
    StatusOption(value: 1),
    StatusOption(value: 2),
    StatusOption(value: 3),
    StatusOption(value: 4),
    StatusOption(value: 5),
    StatusOption(value: 6),
    StatusOption(value: 7),
    StatusOption(value: 8),
    StatusOption(value: 9),
  ];


  @override
  void initState() {
    super.initState();
    _itemsFuture = _loadInitialItems();
    _startEventStream();
  }

  Future<List<JsonMap>> _loadInitialItems() async {
    final loaded = await getStatus();
    final typedList = (loaded as List)
        .whereType()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    if (!_isSeeded && mounted) {
      _items = typedList;
      _isSeeded = true;
    }
    return typedList;
  }

  void _startEventStream()
  {
    _eventStream = getEventStream().listen(
      _handleEvent,
      onError: (Object error)
      {
        if (!mounted) return;
        setState(() {_streamError = '$error';});
      },
      onDone: () {debugPrint("SSE stream closed");},
      cancelOnError: false
    );
  }

  void _handleEvent(Map<String, dynamic> event)
  {
    final eventType = event['event'] as String? ?? 'message';
    final payload = event['data'];

    if (!mounted) return;
    setState(() {
      _latestEventType = eventType;
      _latestEventData = payload;
    });

    switch (eventType)
    {
    case 'user_update':
      debugPrint("User update");
      if (payload is Map) {
        _applyItemUpdate(Map<String, dynamic>.from(payload));
      }
      break;

      case 'alert':
        break;

      default:
        debugPrint('Unhandled SSE event "$eventType": $payload');
    }
  }

  void _applyItemUpdate(Map<String, dynamic> updatedItem)
  {
    final id = updatedItem['username'];
    if (id == null || !mounted) return;

    setState(() {
      final index = _items.indexWhere((item) => item['username'] == id);
      if (index != -1) {
        _items[index] = {
          ..._items[index],
          ...updatedItem,
        };
      } else {
        _items.add(updatedItem);
      }
    });
  }

  void _sendStatusUpdate(int code) async
  {
    final success = await setStatus(code);
    if (!success)
    {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('error setting status')),
      );
    }
  }

  @override
  void dispose() {
    _eventStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Failed to load: ${snapshot.error}');
        }

        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(child: Text('No users found.'));
        }

        final username = (AuthSession.username)?.toLowerCase() ?? '';
        final userIndex = _items.indexWhere((item) => item['username'] == username);

        if (userIndex < 0)
        {
          return const Center(child: Text('Current user not found.'));
        }

        final visibleItems = List.of(items)..removeAt(userIndex);

        return Column(
          children: [
            Builder(
              builder: (context)
              {
                final colorScheme = Theme.of(context).colorScheme;
                final screenWidth = MediaQuery.sizeOf(context).width;
                final scaleFactor = screenWidth / 800;

                final currentUser = _items[userIndex];
                final currentStatus = currentUser["status"];
                final _nextStatus = nextStatus(currentStatus);
                final usernameScale = 32 * scaleFactor;
                final headlineScale = 16 * scaleFactor;
                final baseTextScale = 8 * scaleFactor;
                final borderRadius = 8 * scaleFactor;

                return Padding(
                  padding: EdgeInsetsGeometry.directional(bottom: 24 * scaleFactor),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(borderRadius)
                    ),
                    child: Padding(
                      padding: EdgeInsetsGeometry.all(8 * scaleFactor),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Current user:",
                                style: TextStyle(
                                  fontSize: baseTextScale
                                )
                              ),
                              Text(
                                username,
                                style: TextStyle(
                                  fontSize: usernameScale,
                                  fontWeight: FontWeight.bold
                                )
                              ),
                            ]
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(borderRadius)
                            ),
                            child: Padding(
                              padding: EdgeInsetsGeometry.all(8 * scaleFactor),
                              child: Table(
                                defaultColumnWidth: const IntrinsicColumnWidth(),
                                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                children: [
                                  TableRow(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          right: 4 * scaleFactor,
                                          bottom: 4 * scaleFactor,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Status',
                                              style: TextStyle(
                                                fontSize: headlineScale,
                                                height: 1.1,
                                              ),
                                            ),
                                            Text(
                                              statusLabel(currentUser['status']),
                                              style: TextStyle(
                                                fontSize: baseTextScale,
                                                color: statusColors(currentUser['status']),
                                                height: 1.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: 4 * scaleFactor,
                                          bottom: 4 * scaleFactor,
                                        ),
                                        child: Align(
                                          alignment: Alignment.center,
                                          child: StatusDisplay(
                                            status: currentUser['status'],
                                            size: 32 * scaleFactor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          right: 2 * scaleFactor,
                                          top: 4 * scaleFactor,
                                          bottom: 2 * scaleFactor,
                                        ),
                                        child: IntrinsicWidth(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              DropdownMenu<int>(
                                                initialSelection: _selectedStatus,
                                                label: const Text('Status'),
                                                onSelected: (int? newValue) {
                                                  if (newValue == null) return;
                                                  setState(() {
                                                    _selectedStatus = newValue;
                                                  });
                                                },
                                                dropdownMenuEntries: _statusOptions
                                                    .map(
                                                      (option) => DropdownMenuEntry<int>(
                                                        value: option.value,
                                                        label: option.label,
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                              SizedBox(height: 2 * scaleFactor),
                                              TextButton(
                                                onPressed: () {
                                                  _sendStatusUpdate(_selectedStatus);
                                                },
                                                style: TextButton.styleFrom(
                                                  backgroundColor: statusColors(_selectedStatus).withAlpha(40),
                                                  foregroundColor: statusColors(_selectedStatus),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                                child: const Text('set status'),
                                              ),
                                            ],
                                          )
                                        )
                                      ),
                                      TableCell(
                                        verticalAlignment: TableCellVerticalAlignment.fill,
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            left: 2 * scaleFactor,
                                            top: 4 * scaleFactor,
                                            bottom: 2 * scaleFactor,
                                          ),
                                          child: SizedBox.expand(
                                            child: TextButton(
                                              onPressed: () => _sendStatusUpdate(_nextStatus),
                                              style: TextButton.styleFrom(
                                                minimumSize: Size.zero,
                                                backgroundColor: statusColors(_nextStatus).withAlpha(40),
                                                foregroundColor: statusColors(_nextStatus),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: Text(
                                                'next status\n$_nextStatus - ${statusLabel(_nextStatus)}',
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ],
                              )
                            )
                          )
                        ]
                      )
                    )
                  )
                );
              }
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = 12.0;
                  const xWeight = 2;
                  const yWeight = 1;

                  const tileAspectRatio = xWeight / yWeight;

                  final double n = visibleItems.length.toDouble();
                  final double w = constraints.maxWidth;
                  final double h = constraints.maxHeight;
                  final double s = spacing;
                  final double a = tileAspectRatio;

                  final int crossAxisCount;
                  if (visibleItems.length <= 1 || h <= 0 || w <= 0) {
                    crossAxisCount = 1;
                  } else {
                    final double quadA = a * h;
                    final double quadB = -n * s * (a - 1.0);
                    final double quadC = -n * (w + s);
                    final double discriminant = math.max(0.0, quadB * quadB - 4.0 * quadA * quadC);

                    final double minCols = (-quadB + math.sqrt(discriminant)) / (2.0 * quadA);
                    crossAxisCount = minCols.ceil().clamp(1, visibleItems.length);
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: spacing,
                      crossAxisSpacing: spacing,
                      childAspectRatio: xWeight / yWeight,
                    ),
                    itemBuilder: (context, index) {
                      final item = visibleItems[index];
                      return StatusWidget(
                        username: item["username"],
                        status: item["status"],
                        info: item["info"]
                      );
                    },
                  );
                }
              )
            )
          ]
        );
      },
    );
  }
}