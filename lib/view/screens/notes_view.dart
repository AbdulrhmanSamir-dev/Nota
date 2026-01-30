import 'dart:developer';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/notes_bloc/notes_bloc.dart';
import '../../data/models/note_model.dart';
import '../../services/cloudinary_service.dart';
import '../../services/local_notif_service.dart';
import '../../services/notes_bloc_actions.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/note_widget.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key, required this.categoryId, required this.userId});

  final String categoryId, userId;

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  TextEditingController noteTitle = TextEditingController();

  TextEditingController noteContent = TextEditingController();

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  String categoryName = '';

  bool isLoading = false;

  File? file;
  String? uploadedImageUrl;

  DateTime? selectedReminder;

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage({required ImageSource source}) async {
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      file = File(pickedFile.path);
      setState(() {});
    }
  }

  Future<String?> uploadImageToCloudinary() async {
    if (file == null) return null;
    setState(() => isLoading = true);
    try {
      final url = await CloudinaryService.uploadImage(file!);
      if (url == null || url.isEmpty) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: tr('error_title'),
          desc: 'Image Error, Try Again',
          btnOkOnPress: () {},
        ).show();
        return null;
      }
      uploadedImageUrl = url;
      return url;
    } catch (e) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: tr('error_title'),
        desc: 'Upload failed: ${e.toString()}',
        btnOkOnPress: () {},
      ).show();
      return null;
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void removeSelectedImage() {
    file = null;
    uploadedImageUrl = null;
    setState(() {});
  }

  getCurrentCategory() async {
    DocumentSnapshot categoryDoc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .collection('categories')
            .doc(widget.categoryId)
            .get();
    if (categoryDoc.exists) {
      setState(() {
        categoryName = categoryDoc['name'];
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    getCurrentCategory();
    context.read<NotesBloc>().add(
      LoadNotesEvent(widget.categoryId, widget.userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = NotesBlocActions(context);

    double screenHeight = MediaQuery.sizeOf(context).height;
    double screenWidth = MediaQuery.sizeOf(context).width;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            categoryName.isEmpty ? tr("notes") : '${tr("note")}$categoryName ',
          ),
          actions: <Widget>[
            BlocBuilder<NotesBloc, NotesState>(
              builder: (context, state) {
                return IconButton(
                  onPressed: () {
                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.warning,
                      title: tr("delete"),
                      desc: tr("delete_desc"),
                      btnCancelOnPress: () {},
                      btnOkOnPress: () {
                        actions.deleteAllNotes(
                          widget.categoryId,
                          widget.userId,
                        );
                      },
                    ).show();
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                );
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.lime,
          onPressed: () {
            noteTitle.clear();
            noteContent.clear();
            file = null;
            uploadedImageUrl = null;
            showModalBottomSheet(
              isScrollControlled: true,
              useSafeArea: true,
              showDragHandle: true,
              context: context,
              builder: (context) {
                // return Text('data');
                return Padding(
                  padding: EdgeInsets.only(
                    top: 8.0,
                    right: 8,
                    left: 8,
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: formState,
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: noteTitle,
                            title: tr("note_title"),
                            hintText: tr("note_title_hint"),
                          ),
                          SizedBox(height: screenHeight * .4 * .1),
                          Container(
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // title
                                Text(
                                  tr("note_content"),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                  ),
                                ),
                                TextFormField(
                                  maxLines: 5,
                                  controller: noteContent,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  validator: (textValue) {
                                    if (textValue == null ||
                                        textValue.isEmpty) {
                                      return 'REQUIRED!';
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    hintText: tr("note_content_hint"),

                                    filled: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(50),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(50),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                  ),
                                ),
                                if (file != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Stack(
                                      children: [
                                        Image.file(
                                          file!,
                                          height: 150,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned(
                                          right: 8,
                                          top: 8,
                                          child: CircleAvatar(
                                            backgroundColor: Colors.black54,
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.close,
                                                color: Colors.white,
                                              ),
                                              onPressed: removeSelectedImage,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: SizedBox(
                                        height: 40,
                                        width: screenWidth * .4,
                                        child: ElevatedButton.icon(
                                          onPressed: () async {
                                            await pickImage(
                                              source: ImageSource.gallery,
                                            );
                                          },

                                          icon: const Icon(
                                            Icons.photo_library,
                                          ),
                                          label: Text(tr("gallery")),
                                        ),
                                      ),
                                    ),

                                    Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: SizedBox(
                                        height: 40,
                                        width: screenWidth * .4,
                                        child: ElevatedButton.icon(
                                          onPressed: () async {
                                            await pickImage(
                                              source: ImageSource.camera,
                                            );
                                          },
                                          icon: const Icon(Icons.camera_alt),
                                          label: Text(tr("camera")),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          TextButton.icon(
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                              );

                              if (pickedDate != null) {
                                final pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );

                                if (pickedTime != null) {
                                  setState(() {
                                    selectedReminder = DateTime(
                                      pickedDate.year,
                                      pickedDate.month,
                                      pickedDate.day,
                                      pickedTime.hour,
                                      pickedTime.minute,
                                    );
                                  });
                                }
                              }
                            },
                            icon: const Icon(Icons.alarm),
                            label: Text(
                              selectedReminder == null
                                  ? tr("reminder")
                                  : "${tr("alarm")} ${selectedReminder!.day}/${selectedReminder!.month} - ${selectedReminder!.hour}:${selectedReminder!.minute.toString().padLeft(2, '0')}",
                            ),
                          ),

                          SizedBox(height: screenHeight * .03),

                          isLoading ? Center(child: CircularProgressIndicator.adaptive()):CustomButton(
                            title: tr("add_note"),
                            onPressed: () async {
                              if (noteTitle.text.trim().isEmpty || noteContent.text.trim().isEmpty) {
                                AwesomeDialog(
                                  context: context,
                                  dialogType: DialogType.warning,
                                  title: tr("error_title"),
                                  desc: tr("invalid_data"),
                                  btnOkOnPress: () {},
                                ).show();
                                return;
                              }

                              setState(() => isLoading = true);

                              String? imageUrl;

                              try {
                                // ✅ لو في صورة نحاول نرفعها
                                if (file != null) {
                                  imageUrl = await uploadImageToCloudinary();
                                  if (imageUrl == null) {
                                    throw Exception("Image upload failed");
                                  }
                                }

                                final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
                                // ✅ إنشاء النوت بعد نجاح الرفع
                                final note = NoteModel(
                                  id: notificationId.toString(),
                                  title: noteTitle.text.trim(),
                                  content: noteContent.text.trim(),
                                  createdAt: Timestamp.now(),
                                  userId: widget.userId,
                                  categoryId: widget.categoryId,
                                  imageUrl: imageUrl,
                                  isFav: false,
                                  notificationId: notificationId,
                                  reminderAt: selectedReminder != null
                                      ? Timestamp.fromDate(selectedReminder!)
                                      : null,
                                );

                                 NotesBlocActions(context).addNote(widget.categoryId, note, widget.userId,imageFile: file);
                                // ✅ لو الملاحظة فيها تذكير (reminderAt) نعمل إشعار مخصص بالصورة
                                if (selectedReminder != null) {
                                  try {
                                    await NotificationService.cancelNotificationById(notificationId);
                                    await NotificationService.scheduleNotification(
                                      id: notificationId,
                                      title: note.title,
                                      body: note.content,
                                      imageUrl: note.imageUrl,
                                      scheduledTime: selectedReminder!,
                                    );
                                  } catch (e, st) {
                                    log('Notification scheduling failed: $e\n$st');
                                    // ممكن تعرض snackbar بس متمنعش الـ pop
                                  }

                                }


                                await Future.delayed(const Duration(milliseconds: 300)); // تهدئة صغيرة لتفادي freeze


                                NotesBlocActions(context).loadNotes(widget.categoryId, widget.userId);
                                if (mounted) {
                                  setState(() {
                                    isLoading = false;
                                    noteTitle.clear();
                                    noteContent.clear();
                                    file = null;
                                    uploadedImageUrl = null;
                                    selectedReminder = null;
                                  });
                                  Navigator.pop(context);
                                }
                              } catch (e) {
                                if (mounted) {
                                  setState(() => isLoading = false);
                                  AwesomeDialog(
                                    context: context,
                                    dialogType: DialogType.error,
                                    title: "فشل حفظ الملاحظة",
                                    desc: e.toString(),
                                    btnOkOnPress: () {},
                                  ).show();
                                }
                              }
                            },

                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
          child:  Icon(Icons.add,color: Colors.lime.shade900,),
        ),
        body: BlocConsumer<NotesBloc, NotesState>(
          listener: (context, state) {
            if (state is NotesErrorState) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.error,
                title: 'ERROR',
                desc: state.errorMsg.toString() ?? 'Something went wrong.',
                btnOkOnPress: () {},
              ).show();
            }
          },
          builder: (context, state) {
            if (state is NotesLoadingState) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NotesLoadedState) {
              final notes = state.notes;
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (notes.isEmpty) {
                return Center(child: Text(tr("no_notes")));
              }

              return ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  return NoteWidget(
                    key: ValueKey(notes[index].id),
                    categoryId: widget.categoryId,
                    userId: widget.userId,
                    index: index,
                    note: notes[index],
                    newValue: false,
                    noteId: notes[index].id,
                    onNoteUpdated: (updatedNote) {
                      setState(() {
                        notes[index] = updatedNote;
                      });
                    },
                  );
                },
              );

            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
