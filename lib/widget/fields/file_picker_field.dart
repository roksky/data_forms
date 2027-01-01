// ignore_for_file: must_be_immutable

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:data_forms/core/field_callback.dart';
import 'package:data_forms/core/form_style.dart';
import 'package:data_forms/model/fields_model/file_picker_model.dart';
import 'package:data_forms/model/state_manager.dart';
import 'notifyable_stateful_widget.dart';

class FormFilePickerField extends NotifiableStatefulWidget<List<PlatformFile>> {
  late FormFilePickerModel model;
  final FormStyle formStyle;

  FormFilePickerField(this.model, this.formStyle, {super.key});
  List<PlatformFile> _files = [];

  @override
  State<FormFilePickerField> createState() => _GSFilePickerFieldState();

  @override
  FormFieldValue<List<PlatformFile>> getValue() {
    return FormFieldValue.platFormFiles(_files);
  }

  @override
  bool isValid() {
    if (!(model.required ?? false)) {
      return true;
    } else {
      return (_files).isNotEmpty;
    }
  }
}

class _GSFilePickerFieldState extends State<FormFilePickerField> {
  StateManager? _stateManager;

  Future<void> _pickFiles() async {
    final List<PlatformFile> result;
    if (widget.model.allowMultiple) {
      result = await FilePicker.pickFiles(
        type: widget.model.fileType,
        allowedExtensions: widget.model.allowedExtensions,
      );
    } else {
      final file = await FilePicker.pickFile(
        type: widget.model.fileType,
        allowedExtensions: widget.model.allowedExtensions,
      );
      result = file == null ? [] : [file];
    }

    if (result.isNotEmpty) {
      setState(() {
        widget._files = result;
        _stateManager?.set(widget.model.tag, widget._files);
      });
    }
  }

  void _removeAttachment(int index) {
    setState(() {
      widget._files.removeAt(index);
      _stateManager?.set(widget.model.tag, widget._files);
    });
  }

  @override
  Widget build1(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ElevatedButton(
              onPressed: _pickFiles,
              child: Text(
                widget.model.hint ?? 'Attach Files',
                textAlign: TextAlign.center,
                softWrap: true,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            itemCount: widget._files.length,
            itemBuilder: (context, index) {
              final file = widget._files[index];
              return GestureDetector(
                onTap: () => _removeAttachment(index),
                child: FilePreview(file, (file) => _removeAttachment(index)),
              );
            },
          ),
          SizedBox(height: 10),
          Center(
            child:
                widget._files.isNotEmpty
                    ? Text(
                      "You have selected ${widget._files.length} files",
                      textAlign: TextAlign.center,
                      softWrap: true,
                    )
                    : Text(
                      'No files attached',
                      textAlign: TextAlign.center,
                      softWrap: true,
                    ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _stateManager = Provider.of<StateManager>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          Center(
            child: ElevatedButton(
              onPressed: _pickFiles,
              child: Text(
                widget.model.hint ?? 'Attach Files',
                textAlign: TextAlign.center,
                softWrap: true,
              ),
            ),
          ),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              // Set the scroll direction to horizontal
              itemCount: widget._files.length,
              // Number of items in the list
              itemBuilder: (context, index) {
                final attachment = widget._files[index];
                return SizedBox(
                  width: 90,
                  height: 90, // Set a fixe
                  child: FilePreview(
                    attachment,
                    (attachment) => _removeAttachment(index),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 10),
          widget._files.isNotEmpty
              ? Text(
                "You have selected ${widget._files.length} files",
                textAlign: TextAlign.center,
                softWrap: true,
              )
              : Text(
                'No files attached',
                textAlign: TextAlign.center,
                softWrap: true,
              ),
        ],
      ),
    );
  }
}

class FilePreview extends StatelessWidget {
  final PlatformFile file;
  final Function(PlatformFile file) onTap;

  const FilePreview(this.file, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: GestureDetector(
        onTap: () => onTap(file),
        child: Card(
          child: Center(
            child: Column(
              children: [
                _getFileIcon(file.extension ?? ''),
                Text(
                  file.name,
                  style: TextStyle(fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Icon _getFileIcon(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icon(Icons.image, size: 45);
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'mkv':
        return Icon(Icons.videocam, size: 45);
      case 'pdf':
        return Icon(Icons.picture_as_pdf, size: 45);
      case 'doc':
      case 'docx':
        return Icon(Icons.description, size: 45);
      default:
        return Icon(Icons.insert_drive_file, size: 45);
    }
  }
}
