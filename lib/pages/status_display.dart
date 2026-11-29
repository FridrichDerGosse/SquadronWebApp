import 'package:material_ui/material_ui.dart';
import 'package:squadron_web_app/misc/constants.dart';


class StatusDisplay extends StatelessWidget
{
  final int status;
  final double size;

  const StatusDisplay({
    super.key,
    required this.status,
    required this.size
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: statusColors(status).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(size / 4),
            border: Border.all(
              color: statusColors(status).withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$status',
            style: TextStyle(
              fontSize: size / 2,
              fontWeight: FontWeight.bold
            ),
            textAlign: TextAlign.center
          ),
        )
      )
    );
  }
}