import 'package:flutter/material.dart';

class AnotherAuthWay extends StatelessWidget {
  const AnotherAuthWay({
    super.key,
    required this.haveAccountOrNot,
    required this.authWay,
    required this.onTap,
  });

  final String haveAccountOrNot;
  final String authWay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(haveAccountOrNot, style: const TextStyle(fontSize: 15)),
          GestureDetector(
              onTap: onTap,
              child: Text(authWay, style: const TextStyle(fontSize: 15, color: Colors.blue))),
        ],
      ),
    );
  }
}
