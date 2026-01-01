import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';

class DepartmentDesignationsPage extends StatefulWidget {
  final String departmentName;
  final List<String> initialDesignations;

  const DepartmentDesignationsPage({
    Key? key,
    required this.departmentName,
    required this.initialDesignations,
  }) : super(key: key);

  @override
  State<DepartmentDesignationsPage> createState() =>
      _DepartmentDesignationsPageState();
}

class _DepartmentDesignationsPageState
    extends State<DepartmentDesignationsPage> {
  late List<String> designations;
  final TextEditingController _addController = TextEditingController();
  final TextEditingController _editController = TextEditingController();
  bool _showAddForm = false;
  int _editingIndex = -1;

  @override
  void initState() {
    super.initState();
    designations = List.from(widget.initialDesignations);
  }

  @override
  void dispose() {
    _addController.dispose();
    _editController.dispose();
    super.dispose();
  }

  void _showAddDesignationForm() {
    setState(() {
      _showAddForm = true;
    });
  }

  void _hideAddDesignationForm() {
    setState(() {
      _showAddForm = false;
      _addController.clear();
    });
  }

  void _addDesignation() {
    if (_addController.text.trim().isNotEmpty) {
      setState(() {
        designations.add(_addController.text.trim());
        _showAddForm = false;
        _addController.clear();
      });
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.designationAddedSuccessfully);
    }
  }

  void _startEditDesignation(int index) {
    setState(() {
      _editingIndex = index;
      _editController.text = designations[index];
    });
  }

  void _saveEditDesignation() {
    if (_editController.text.trim().isNotEmpty) {
      setState(() {
        designations[_editingIndex] = _editController.text.trim();
        _editingIndex = -1;
        _editController.clear();
      });
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.designationUpdatedSuccessfully);
    }
  }

  void _cancelEditDesignation() {
    setState(() {
      _editingIndex = -1;
      _editController.clear();
    });
  }

  void _deleteDesignation(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:  Text('${AppLocalizations.of(context)!.deleteDesignation}'),
          content: Text(
              '${AppLocalizations.of(context)!.areYouSureYouWantToDelete} "${designations[index]}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child:  Text('${AppLocalizations.of(context)!.cancel}'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  designations.removeAt(index);
                });
                Navigator.of(context).pop();
                DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.designationDeletedSuccessfully);
              },
              style: TextButton.styleFrom(
                foregroundColor: DColors.warning,
              ),
              child:  Text('${AppLocalizations.of(context)!.delete}'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('${widget.departmentName} ${AppLocalizations.of(context)!.designations}'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey[300],
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.departmentName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.manageDesignationsForThisDepartment,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _showAddDesignationForm,
                    icon: const Icon(Icons.add),
                    label:  Text('${AppLocalizations.of(context)!.addDesignation}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Add Form Section
          if (_showAddForm)
            Container(
              width: double.infinity,
              color: Colors.white,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    AppLocalizations.of(context)!.addNewDesignation,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _addController,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.enterDesignationName,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: DColors.primary),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                          onSubmitted: (_) => _addDesignation(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _addDesignation,
                        icon: const Icon(Icons.save, size: 18),
                        label:  Text(AppLocalizations.of(context)!.save),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _hideAddDesignationForm,
                        icon: const Icon(Icons.close, size: 18),
                        label:  Text('${AppLocalizations.of(context)!.cancel}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Designations List Section
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              margin: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)!.designations} (${designations.length})',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Expanded(
                    child: designations.isEmpty
                        ?  Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.work_outline,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            '${AppLocalizations.of(context)!.noDesignationsFound}',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${AppLocalizations.of(context)!.clickAddDesignationToGetStarted}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: designations.length,
                      itemBuilder: (context, index) {
                        final designation = designations[index];
                        final isEditing = _editingIndex == index;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: isEditing
                              ? Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _editController,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(6),
                                    ),
                                    contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8),
                                  ),
                                  onSubmitted: (_) =>
                                      _saveEditDesignation(),
                                  autofocus: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: _saveEditDesignation,
                                icon: const Icon(Icons.save),
                                style: IconButton.styleFrom(
                                  backgroundColor: DColors.success,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _cancelEditDesignation,
                                icon: const Icon(Icons.close),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.grey[600],
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          )
                              : Row(
                            children: [
                              Expanded(
                                child: Text(
                                  designation,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    _startEditDesignation(index),
                                icon: const Icon(Icons.edit),
                                style: IconButton.styleFrom(
                                  foregroundColor: DColors.primary,
                                ),
                                tooltip: AppLocalizations.of(context)!.editDesignation,
                              ),
                              IconButton(
                                onPressed: () =>
                                    _deleteDesignation(index),
                                icon: const Icon(Icons.delete),
                                style: IconButton.styleFrom(
                                  foregroundColor: DColors.warning,
                                ),
                                tooltip: AppLocalizations.of(context)!.deleteDesignation,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Note Section
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: DColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${AppLocalizations.of(context)!.noteChangesAreSavedAutomatically}.',
                    style: TextStyle(
                      color: DColors.primary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}