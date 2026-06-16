import 'package:flutter/material.dart';

// A reusable info card used on the home screen to show small pieces of
// information such as battery level or the current location name.
class InfoCard extends StatefulWidget {
  String title;
  String value;
  IconData icon;
  InfoCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  State<InfoCard> createState() => _InfoCardState();
}

class _InfoCardState extends State<InfoCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: BorderSide(
          color: const Color.fromARGB(255, 22, 60, 150),
          width: 1.0,
        ),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Column(
              mainAxisAlignment: .start,
              crossAxisAlignment: .start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: Color.fromARGB(255, 22, 60, 150),
                  ),
                ),
                SizedBox(
                  width: 90,
                  child: Text(
                    widget.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 233, 233, 233),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7.0),
                  child: Icon(
                    widget.icon,
                    color: const Color.fromARGB(255, 22, 60, 150),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
