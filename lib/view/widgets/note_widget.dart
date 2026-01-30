import 'dart:developer';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';

import '../../data/models/note_model.dart';
import '../../services/cloudinary_service.dart';
import '../../services/favorite_bloc_actions.dart';
import '../../services/local_notif_service.dart';
import '../../services/notes_bloc_actions.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

class NoteWidget extends StatefulWidget {
  const NoteWidget({
    super.key,
    required this.categoryId,
    required this.userId,
    required this.index,
    required this.note,
    required this.newValue,
    required this.noteId,
    this.onNoteUpdated,
  });

  final String categoryId, userId, noteId;
  final int index;
  final NoteModel note;
  final bool newValue;
  final Function(NoteModel)? onNoteUpdated;

  @override
  State<NoteWidget> createState() => _NoteWidgetState();
}

class _NoteWidgetState extends State<NoteWidget> {
  TextEditingController noteTitle = TextEditingController();

  TextEditingController noteContent = TextEditingController();

  GlobalKey<FormState> formState = GlobalKey<FormState>();

  String categoryName = '';

  bool isLoading = false;

  Timestamp? selectedReminder;

  late NoteModel updatedNote;

  bool isFav = false;
  File? selectedImageFile;
  final ImagePicker picker = ImagePicker();
  String? currentImageUrl;

  @override
  void initState() {
    super.initState();
    updatedNote = widget.note;
    currentImageUrl = updatedNote.imageUrl;
  }

  @override
  void didUpdateWidget(covariant NoteWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // لو النوت اتغيرت (مثلاً بعد الإضافة أو التعديل)، حدث النسخة المحلية
    if (oldWidget.note.id != widget.note.id ||
        oldWidget.note.title != widget.note.title ||
        oldWidget.note.content != widget.note.content ||
        oldWidget.note.reminderAt != widget.note.reminderAt ||
        oldWidget.note.imageUrl != widget.note.imageUrl) {
      setState(() {
        updatedNote = widget.note;
      });
    }
  }

  Future<void> pickImage({required ImageSource source}) async {
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        selectedImageFile = File(pickedFile.path);
      });
    }
  }

  void removeSelectedImage() {
    setState(() {
      selectedImageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final notesBlocActions = NotesBlocActions(context);
    final favoritesBlocActions = FavoritesBlocActions(context);
    double screenHeight = MediaQuery.sizeOf(context).height;
    double screenWidth = MediaQuery.sizeOf(context).width;

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(width: 3, color: Colors.black),
            ),
            child: Center(
              child: Text(
                "${widget.index + 1}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Note Title=========
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    border: BoxBorder.all(width: 3, color: Colors.black54),
                  ),
                  height: screenHeight * .04,
                  child: Text(updatedNote.title),
                ),
                //Note Content========
                InkWell(
                  splashColor: Colors.black54,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(tr("note_content_dialog")),
                          content: Container(
                            constraints: BoxConstraints(
                              maxHeight: screenHeight * .7,
                              maxWidth: screenWidth * .9,
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ====== نص الملاحظة ======
                                  SelectableText(
                                    updatedNote.content,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 16),

                                  // ====== الصورة ======
                                  if (updatedNote.imageUrl != null &&
                                      updatedNote.imageUrl!.isNotEmpty)
                                    SizedBox(
                                      height: screenHeight * .4,
                                      width: screenWidth * .4,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: PhotoView(
                                          imageProvider: NetworkImage(
                                            updatedNote.imageUrl!,
                                          ),
                                          backgroundDecoration:
                                              const BoxDecoration(
                                                color: Colors.transparent,
                                              ),
                                          minScale:
                                              PhotoViewComputedScale.contained,
                                          maxScale:
                                              PhotoViewComputedScale.covered *
                                              3,
                                        ),
                                      ),
                                    )
                                  else
                                    SizedBox.shrink(),

                                  const SizedBox(height: 16),

                                  // ====== المؤقت (التذكير) ======
                                  if (updatedNote.reminderAt != null)
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.alarm,
                                          color: Colors.orange,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "${tr("alarm")}: ${DateFormat('dd/MM/yyyy - HH:mm').format(updatedNote.reminderAt!.toDate())}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(tr("close")),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        width: screenWidth * .65,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadiusGeometry.circular(20),
                          border: BoxBorder.all(width: 3, color: Colors.grey),
                        ),
                        height: screenHeight * .04,
                        child: Center(child: Text(updatedNote.content)),
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        height: screenHeight * .04,
                        width: MediaQuery.sizeOf(context).width * .04,
                        child:
                            updatedNote.imageUrl != null &&
                                    updatedNote.imageUrl!.isNotEmpty
                                ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    updatedNote.imageUrl!,
                                    fit: BoxFit.contain,
                                  ),
                                )
                                : Image.asset(
                                  'assets/images/toDoIcon.png',
                                  fit: BoxFit.contain,
                                ),
                      ),
                    ],
                  ),
                ),
                if (updatedNote.reminderAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.alarm, size: 16, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat(
                            'dd/MM - HH:mm',
                          ).format(updatedNote.reminderAt!.toDate()),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: Container()),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  favoritesBlocActions.toggleFavorite(
                    widget.userId,
                    widget.categoryId,
                    widget.noteId,
                    !updatedNote.isFav,
                  );
                  notesBlocActions.loadNotes(widget.categoryId, widget.userId);
                  favoritesBlocActions.getFavoriteNotes(widget.userId);
                  setState(() {});
                },
                icon: Icon(
                  updatedNote.isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  color: updatedNote.isFav ? Colors.red : null,
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_sharp),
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
                        notesBlocActions.deleteNotes(
                          widget.categoryId,
                          updatedNote.id,
                          widget.userId,
                        );
                        notesBlocActions.loadNotes(
                          widget.categoryId,
                          widget.userId,
                        );
                        favoritesBlocActions.getFavoriteNotes(widget.userId);
                        setState(() => isLoading = false);
                        log('delete done==============================');
                      },
                    ).show();
                  } else if (value == 'edit') {
                    noteTitle.text = updatedNote.title;
                    noteContent.text = updatedNote.content;
                    selectedReminder = updatedNote.reminderAt;

                    AwesomeDialog(
                      context: context,
                      dialogType: DialogType.info,
                      title: tr("edit_title"),
                      desc: tr("edit_desc"),
                      btnCancelOnPress: () {},
                      btnOkOnPress: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          showDragHandle: true,
                          context: context,
                          builder: (context) {
                            return Padding(
                              padding: EdgeInsets.only(
                                top: 8.0,
                                right: 8,
                                left: 8,
                                bottom:
                                    MediaQuery.of(context).viewInsets.bottom,
                              ),
                              child: SizedBox(
                                height: screenHeight * .5,
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      CustomTextField(
                                        controller: noteTitle,
                                        title: tr("note_title"),
                                        hintText: updatedNote.title,
                                      ),
                                      SizedBox(height: screenHeight * .02),

                                      CustomTextField(
                                        controller: noteContent,
                                        title: tr("note_content"),
                                        hintText: updatedNote.content,
                                      ),
                                      SizedBox(height: screenHeight * .02),

                                      // ✅ عرض الصورة الحالية أو الجديدة
                                      if (selectedImageFile != null)
                                        Stack(
                                          children: [
                                            Image.file(
                                              selectedImageFile!,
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
                                                  onPressed:
                                                      removeSelectedImage,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      else if (currentImageUrl != null &&
                                          currentImageUrl!.isNotEmpty)
                                        Stack(
                                          children: [
                                            Image.network(
                                              currentImageUrl!,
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
                                                    Icons.delete,
                                                    color: Colors.white,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      currentImageUrl = null;
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                      const SizedBox(height: 10),

                                      // ========================= alarm row with remove button =========================
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.alarm,
                                            color: Colors.orange,
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton(
                                            onPressed: () async {
                                              final pickedDate = await showDatePicker(
                                                context: context,
                                                initialDate:
                                                    selectedReminder != null
                                                        ? selectedReminder!
                                                            .toDate()
                                                        : (updatedNote
                                                                    .reminderAt !=
                                                                null
                                                            ? updatedNote
                                                                .reminderAt!
                                                                .toDate()
                                                            : DateTime.now()),
                                                firstDate: DateTime.now(),
                                                lastDate: DateTime(2100),
                                              );
                                              if (pickedDate != null) {
                                                final pickedTime =
                                                    await showTimePicker(
                                                      context: context,
                                                      initialTime:
                                                          TimeOfDay.now(),
                                                    );
                                                if (pickedTime != null) {
                                                  final combined = DateTime(
                                                    pickedDate.year,
                                                    pickedDate.month,
                                                    pickedDate.day,
                                                    pickedTime.hour,
                                                    pickedTime.minute,
                                                  );
                                                  setState(() {
                                                    selectedReminder =
                                                        Timestamp.fromDate(
                                                          combined,
                                                        );
                                                  });
                                                }
                                              }
                                            },
                                            child: Text(
                                              selectedReminder != null
                                                  ? DateFormat(
                                                    'dd/MM - HH:mm',
                                                  ).format(
                                                    selectedReminder!.toDate(),
                                                  )
                                                  : (updatedNote.reminderAt !=
                                                          null
                                                      ? DateFormat(
                                                        'dd/MM - HH:mm',
                                                      ).format(
                                                        updatedNote.reminderAt!
                                                            .toDate(),
                                                      )
                                                      : tr("reminder")),
                                              style: const TextStyle(
                                                color: Colors.orange,
                                              ),
                                            ),
                                          ),

                                          // remove reminder button
                                          if (selectedReminder != null ||
                                              updatedNote.reminderAt != null)
                                            IconButton(
                                              icon: const Icon(
                                                Icons.close,
                                                color: Colors.redAccent,
                                              ),
                                              tooltip: tr("remove_reminder"),
                                              onPressed: () async {
                                                await NotificationService.cancelNotificationById(
                                                  updatedNote.id.hashCode,
                                                );

                                                final updated = updatedNote
                                                    .copyWith(reminderAt: null);

                                                // ✅ أولاً: حدّث الـ UI محلياً
                                                if (mounted) {
                                                  setState(() {
                                                    updatedNote = updated;
                                                    selectedReminder =
                                                        null; // مهم جدًا لتحديث النص داخل bottomsheet
                                                  });
                                                }

                                                // ✅ ثم أبلغ الواجهة الأم
                                                if (widget.onNoteUpdated !=
                                                    null) {
                                                  widget.onNoteUpdated!(
                                                    updated,
                                                  );
                                                }

                                                // ✅ حدّث Firestore
                                                 NotesBlocActions(
                                                  context,
                                                ).updateNotes(
                                                  widget.categoryId,
                                                  updated,
                                                  widget.userId,
                                                );

                                                // ✅ بعد نجاح الحذف، اعرض رسالة
                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        tr(
                                                          "reminder_deleted_success",
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }

                                                // ✅ وأخيرًا، اقفل الـ BottomSheet
                                                if (Navigator.canPop(context)) {
                                                  Navigator.of(context).pop();
                                                }
                                              },
                                            ),
                                        ],
                                      ),

                                      // ========================= end alarm row =========================
                                      SizedBox(height: screenHeight * .02),

                                      CustomButton(
                                        title: tr("update"),
                                        onPressed: () async {
                                          if (noteTitle.text.isEmpty ||
                                              noteContent.text.isEmpty) {
                                            AwesomeDialog(
                                              context: context,
                                              dialogType: DialogType.warning,
                                              title: tr("error_title"),
                                              desc: tr("invalid_data"),
                                              btnOkOnPress: () {},
                                            ).show();
                                            return;
                                          }

                                          String? imageUrl = currentImageUrl;

                                          // ✅ لو المستخدم اختار صورة جديدة
                                          if (selectedImageFile != null) {
                                            imageUrl =
                                                await CloudinaryService.uploadImage(
                                                  selectedImageFile!,
                                                );
                                          }

                                          // ✅ تحديث النوت في Firestore
                                          notesBlocActions.updateNotes(
                                            widget.categoryId,
                                            NoteModel(
                                              id: updatedNote.id,
                                              title: noteTitle.text,
                                              content: noteContent.text,
                                              userId: widget.userId,
                                              categoryId: widget.categoryId,
                                              isFav: updatedNote.isFav,
                                              createdAt: updatedNote.createdAt,
                                              imageUrl: imageUrl,
                                              reminderAt:
                                                  selectedReminder ??
                                                  updatedNote.reminderAt,
                                            ),
                                            widget.userId,
                                          );

                                          final idToUse = updatedNote.notificationId ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
                                          // ✅ لو فيه تذكير، نعمل له إشعار
                                          if (selectedReminder != null) {
                                            await NotificationService.cancelNotificationById(
                                              idToUse,
                                            );
                                            await NotificationService.scheduleNotification(
                                              id: idToUse,
                                              title: noteTitle.text,
                                              body: noteContent.text,
                                              imageUrl: imageUrl,
                                              scheduledTime:
                                                  selectedReminder!.toDate(),
                                            );
                                          }

                                          // ✅ ندي Firebase فرصة يحدث البيانات
                                          await Future.delayed(
                                            const Duration(milliseconds: 200),
                                          );

                                          // ✅ نعيد تحميل النوتس والفيفوريت
                                          notesBlocActions.loadNotes(
                                            widget.categoryId,
                                            widget.userId,
                                          );
                                          favoritesBlocActions.getFavoriteNotes(
                                            widget.userId,
                                          );

                                          // ✅ نقفل الـ BottomSheet
                                          Navigator.pop(context);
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
                    ).show();
                  }
                },
                itemBuilder:
                    (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, color: Colors.green),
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
            ],
          ),
        ],
      ),
    );
  }
}
