import 'package:material_ui/material_ui.dart';

import 'package:squadron_web_app/misc/constants.dart';
import 'package:squadron_web_app/http_helper.dart';
import 'status_display.dart';


class ServerStatusPage extends StatefulWidget
{
  const ServerStatusPage({super.key});

  @override
  State<ServerStatusPage> createState() => _ServerStatusPage();
}

class _ServerStatusPage extends State<ServerStatusPage>
{
  late final Future _statusFuture;

  @override
  void initState() {
    super.initState();
    _statusFuture = fetchStatus();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _statusFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Failed to load: ${snapshot.error}');
        }

        final data = snapshot.data!;
        final serverStatus = data['status'] as int? ?? 6;
        final baseStyle = Theme.of(context).textTheme.headlineMedium ?? const TextStyle();

        return LayoutBuilder(
          builder: (context, constraints)
          {
            final availableWidth = constraints.maxWidth;
            final availableHeight = constraints.maxHeight;

            final scaleFactor = availableWidth / 800;

            return Column(
              children: [
                Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16 * scaleFactor),
                    ),
                    child: Padding(
                    padding: EdgeInsets.all(12 * scaleFactor),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Server status",
                              style: TextStyle(
                                fontSize: 48 * scaleFactor,
                                height: 1.05,
                              ),
                            ),
                            SizedBox(height: 2 * scaleFactor), // gap
                            Text(  // status text
                              statusLabel(serverStatus),
                              style: TextStyle(
                                color: statusColors(serverStatus),
                                fontSize: 16 * scaleFactor,
                                height: 1.1,
                              ),
                            ),
                          ]
                        ),
                        StatusDisplay(status: serverStatus, size: 64 * scaleFactor)
                      ],
                    )
                  )
                )
              ]
            );
          }
        );
      },
    );
  }
}