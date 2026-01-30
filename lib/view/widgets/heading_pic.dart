import 'package:flutter/material.dart';

class HeadingPic extends StatelessWidget {
  const HeadingPic({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height*.2,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          alignment: Alignment.center,
          height: 90,
          width: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Colors.grey.shade300,
          ),
          child: Image.asset('assets/images/toDoHeader.png'),
        ),
      ),
    );
  }
}
