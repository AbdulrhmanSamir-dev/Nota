import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../bloc/theme/theme_bloc.dart';
import '../../services/category_bloc_actions.dart';
import '../screens/notes_view.dart';
import 'custom_text_field.dart';

class CategoryItemWidget extends StatefulWidget {
  const CategoryItemWidget({
    super.key,
    required this.docId,
    required this.oldName,
    this.createdAt,
    required this.userId,
  });

  final String docId, oldName, userId;
  final DateTime? createdAt;

  @override
  State<CategoryItemWidget> createState() => _CategoryItemWidgetState();
}

class _CategoryItemWidgetState extends State<CategoryItemWidget> {
  bool isLoading = false;

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  TextEditingController name = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    timeago.setLocaleMessages('en', timeago.EnMessages());
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    name.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryActions = CategoryBlocActions(context);
    double screenHeight = MediaQuery.sizeOf(context).height;
    return isLoading
        ? const Center(child: CircularProgressIndicator.adaptive())
        : SizedBox(
          height: 160,
          child: InkWell(
            splashColor: Colors.blueAccent,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => NotesView(
                        categoryId: widget.docId,
                        userId: widget.userId,
                      ),
                ),
              );
            },
            child: Card(
              elevation: 1,
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) async {
                        if (value == 'delete') {
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.warning,
                            title: tr("delete_title"),
                            desc: tr("delete_desc"),
                            btnCancelOnPress: () {},
                            btnOkOnPress: () async {
                              setState(() => isLoading = true);
                              categoryActions.deleteCategory(
                                widget.docId,
                                widget.userId,
                              );
                              setState(() => isLoading = false);
                            },
                          ).show();
                        } else if (value == 'edit') {
                          AwesomeDialog(
                            context: context,
                            dialogType: DialogType.info,
                            title: tr("edit_title"),
                            desc: tr("edit_desc"),
                            btnCancelOnPress: () {},
                            btnOkOnPress: () {
                              showModalBottomSheet(
                                useSafeArea: true,
                                isScrollControlled: true,
                                showDragHandle: true,
                                context: context,
                                builder: (context) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      top: 12.0,
                                      right: 8,
                                      left: 8,
                                      bottom:
                                          MediaQuery.of(
                                            context,
                                          ).viewInsets.bottom,
                                    ),
                                    child: Form(
                                      key: formState,
                                      child: SizedBox(
                                        height: screenHeight * .4,
                                        child: Column(
                                          children: [
                                            CustomTextField(
                                              controller: name,
                                              title: tr("category_name"),
                                              hintText: widget.oldName,
                                            ),
                                            const SizedBox(height: 10),
                                            isLoading
                                                ? const CircularProgressIndicator.adaptive()
                                                : MaterialButton(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  onPressed: () {
                                                    if (name.text == '') {
                                                      AwesomeDialog(
                                                        context: context,
                                                        dialogType:
                                                            DialogType.warning,
                                                        title: tr(
                                                          "error_title",
                                                        ),
                                                        desc: tr(
                                                          "invalid_data",
                                                        ),
                                                        btnOkOnPress: () {},
                                                      ).show();
                                                      return;
                                                    }
                                                    categoryActions
                                                        .updateCategory(
                                                          widget.docId,
                                                          name.text,
                                                          widget.userId,
                                                        );
                                                    Navigator.pop(context);
                                                  },
                                                  color: Colors.lime,
                                                  child: Text(
                                                    tr("update"),
                                                    style: const TextStyle(
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ).show();
                        }
                      },
                      itemBuilder:
                          (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Icons.edit, color: Colors.blue),
                                  const SizedBox(width: 8),
                                  Text(tr("edit_title")),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(Icons.delete, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Text(tr("delete")),
                                ],
                              ),
                            ),
                          ],
                    ),
                  ),
                  Center(
                    child: BlocBuilder<ThemeBloc, ThemeState>(
                      builder: (context, state) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              state is DarkThemeState
                                  ? 'assets/images/nota_icon.png'
                                  : 'assets/images/nota_icon_black.png',
                              height: 100,
                            ),
                            Text(
                              widget.oldName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                              ),
                              child: Row(
                                children: [
                                  widget.createdAt != null
                                      ? Text(
                                        timeago.format(
                                          widget.createdAt!,
                                          locale: context.locale.languageCode,
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                      : Text(tr("no_date")),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
  }
}
