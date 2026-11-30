import 'package:material_ui/material_ui.dart';

import 'package:squadron_web_app/misc/constants.dart';
import 'package:squadron_web_app/http_helper.dart';
import 'status_display.dart';


class StatusOption {
  final int value;
  final String label;

  StatusOption({
    required this.value,
    String? label,
  }) : label = label ?? '$value - ${statusLabel(value)}';
}


class UserStatusControlWidget extends StatefulWidget
{
  final Map<String, dynamic> currentUser;
  final double width;

  const UserStatusControlWidget({
    super.key,
    required this.width,
    required this.currentUser,
  });

  @override
  State<UserStatusControlWidget> createState() => _UserStatusControlWidget();
}


class _UserStatusControlWidget extends State<UserStatusControlWidget>
{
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
  Widget build(BuildContext context)
  {
    return SizedBox(
      width: widget.width,
      child: AspectRatio(
        aspectRatio: 5/4,
        child: LayoutBuilder(
          builder: (context, constraints)
          {
            // dynamic parameters
            final colorScheme = Theme.of(context).colorScheme;

            final currentStatus = widget.currentUser["status"];
            final _nextStatus = nextStatus(currentStatus);

            final scaleFactor = constraints.maxWidth / 105;
            final buttonBorderRadius = 5 * scaleFactor;
            final buttonTextScale = 5 * scaleFactor;
            final headlineScale = 16 * scaleFactor;
            final baseTextScale = 8 * scaleFactor;
            final borderRadius = 8 * scaleFactor;

            return Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(borderRadius)
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.all(8 * scaleFactor),
                child: Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: IntrinsicColumnWidth(),
                  },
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
                                statusLabel(currentStatus),
                                style: TextStyle(
                                  fontSize: baseTextScale,
                                  color: statusColors(currentStatus),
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
                              status: currentStatus,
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
                            top: 6 * scaleFactor,
                            bottom: 2 * scaleFactor,
                          ),
                          child: IntrinsicWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DropdownMenu<int>(
                                  width: constraints.maxWidth.isFinite ? constraints.maxWidth / 2 : null,
                                  initialSelection: _selectedStatus,
                                  label: Text(
                                    'Status',
                                    style: TextStyle(
                                      fontSize: buttonTextScale
                                    )
                                  ),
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
                                          style: MenuItemButton.styleFrom(
                                            textStyle: TextStyle(
                                              fontSize: buttonTextScale
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                SizedBox(height: 2 * scaleFactor),
                                SizedBox(
                                  height: 12 * scaleFactor,
                                  child: TextButton(
                                    onPressed: () {
                                      _sendStatusUpdate(_selectedStatus);
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: statusColors(_selectedStatus).withAlpha(40),
                                      foregroundColor: statusColors(_selectedStatus),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(buttonBorderRadius),
                                      ),
                                    ),
                                    child: Text(
                                      'set status',
                                      style: TextStyle(
                                        fontSize: buttonTextScale,
                                      )
                                    ),
                                  ),
                                )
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
                                    borderRadius: BorderRadius.circular(buttonBorderRadius),
                                  ),
                                ),
                                child: Text(
                                  'next status\n$_nextStatus - ${statusLabel(_nextStatus)}',
                                    style: TextStyle(
                                      fontSize: buttonTextScale,
                                    )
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
            );
          }
        )
      )
    );
  }
}