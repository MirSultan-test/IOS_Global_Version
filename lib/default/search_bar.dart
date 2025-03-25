

import 'package:flutter/material.dart';

class CustomSearchBar extends StatefulWidget {
  final String title;

  CustomSearchBar({Key? key, this.title = ''}) : super(key: key);

  @override
  _CustomSearchBarState createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  TextEditingController _controller = TextEditingController();

  void _performSearch() {
    String searchText = _controller.text;
    // Perform your search logic here with the searchText
    //print('Searching for: $searchText');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            cursorColor: Theme.of(context).primaryColor,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).primaryColor,
              ),
              hintText: widget.title,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
            onChanged: (value) {
              setState(() {

              });
            },
            onSubmitted: (value) {
              _performSearch(); // Call your search logic here
            },
          ),
        ),
      ],
    );
  }
}




class CustomSearchBar22 extends StatefulWidget {
  final String title;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  const CustomSearchBar22({Key? key, this.title = '', required this.onChanged, required this.onSubmitted})
      : super(key: key);

  @override
  CustomSearchBarState11 createState() => CustomSearchBarState11();
}

class CustomSearchBarState11 extends State<CustomSearchBar22> {
  TextEditingController _controller = TextEditingController();

  void performSearch11() {
    String searchText = _controller.text;
    // Perform your search logic here with the searchText
    //print('Searching for: $searchText');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
          ),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            cursorColor: Theme.of(context).primaryColor,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(context).primaryColor,
              ),
              hintText: widget.title,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
            ),
            onChanged: (value) {
              setState(() {

              });
            },
            onSubmitted: (value) {
              performSearch11(); // Call your search logic here
            },
          ),
        ),
      ],
    );
  }
}


