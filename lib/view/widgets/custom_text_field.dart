import 'package:flutter/material.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.title,
    required this.hintText,
    this.obsecureText = false,
    this.suffixIcon = false,
  });

  final TextEditingController controller;
  final bool obsecureText;
  final bool suffixIcon;
  final String title;
  final String hintText;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obsecureText = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // title
          Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
          ),
          TextFormField(
            controller: widget.controller,
            obscureText: (widget.obsecureText && _obsecureText),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (textValue){
              if(textValue == null || textValue.isEmpty){
                return 'REQUIRED!';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: widget.hintText,
              suffixIcon:
                  widget.suffixIcon
                      ? IconButton(
                        onPressed: () {
                          setState(() {
                            _obsecureText = !_obsecureText;
                          });
                        },
                        icon: Icon(
                          _obsecureText
                              ? Icons.remove_red_eye_rounded
                              : Icons.visibility_off_outlined,
                          color: Colors.black54,
                        ),
                      )
                      : null,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 13,
                horizontal: 20,
              ),

              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: BorderSide(color: Colors.grey.shade800),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: BorderSide(color: Colors.grey.shade800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
