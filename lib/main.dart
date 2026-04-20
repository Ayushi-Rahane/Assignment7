// 1. We import 'material.dart' to use standard Flutter buttons, colors, and layouts.
import 'package:flutter/material.dart';

// 2. We import 'video_player.dart' because this package gives us the tools to play videos.
import 'package:video_player/video_player.dart';

// 3. This is the main entry point of the app. It tells Flutter to start running.
void main() {
  runApp(const MyVideoApp());
}

// 4. This is the root of our application. It sets up the overall theme and title.
class MyVideoApp extends StatelessWidget {
  const MyVideoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cool Video Player',
      // This hides the red "debug" banner in the top corner
      debugShowCheckedModeBanner: false, 
      
      // 5. Let's make the app look really cool with a Dark Theme and Purple colors!
      theme: ThemeData(
        // 'Brightness.dark' makes the default backgrounds dark and text white.
        brightness: Brightness.dark, 
        // We use 'deepPurple' as the main accent color for buttons and bars.
        primarySwatch: Colors.deepPurple,
        // Changes the background of the screen to a soft dark grey instead of pure black.
        scaffoldBackgroundColor: const Color(0xFF1E1E1E), 
        useMaterial3: true,
      ),
      home: const VideoPlayerScreen(),
    );
  }
}

// 6. Our main screen is a 'StatefulWidget' because it needs to remember 
// things that change (like which video is playing, or if it's paused).
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  // This 'controller' is like a remote control for our video.
  late VideoPlayerController _controller;

  // This variable helps us track if the video has finished loading.
  late Future<void> _initializeVideoPlayerFuture;

  // 7. We want to be able to choose between 3 different videos!
  // We put their internet links into a 'List' (a collection of items).
  final List<String> _videoUrls = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://media.w3.org/2010/05/sintel/trailer.mp4',
  ];

  // 8. We also keep a list of simple names for the videos so they look nice on screen.
  final List<String> _videoNames = [
    'Butterfly',
    'Busy Bee',
    'Sintel Trailer',
  ];

  // 9. This variable remembers WHICH video is currently playing. 
  // It starts at 0 (the first video in our list). In coding, lists start counting at 0!
  int _currentVideoIndex = 0;

  @override
  void initState() {
    super.initState();
    // 10. When the screen opens for the very first time, we load the first video.
    _loadVideo(_currentVideoIndex);
  }

  // 11. This is a special function we made. It loads a new video into the player.
  // We give it a number (the 'index' of the video in the list).
  void _loadVideo(int index) {
    // We create a new controller with the URL of the chosen video.
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(_videoUrls[index]),
    );

    // We start loading the video from the internet.
    _initializeVideoPlayerFuture = _controller.initialize();
    
    // We tell the video to repeat automatically when it's done.
    _controller.setLooping(true);
    
    // (Removed auto-play because Chrome blocks videos that play automatically with sound)
  }

  // 12. This function runs when the user clicks a button to switch to a different video.
  void _changeVideo(int newIndex) {
    setState(() {
      // First, we MUST throw away the old video player to save phone memory and battery.
      _controller.dispose();
      
      // Second, we update our memory to remember the new video number.
      _currentVideoIndex = newIndex;
      
      // Finally, we load the new video into our player.
      _loadVideo(_currentVideoIndex);
    });
  }

  @override
  void dispose() {
    // ALWAYS clean up when the app is closed completely.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Awesome Video Player', 
          style: TextStyle(fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
        // Make the top bar a strong purple color
        backgroundColor: Colors.deepPurpleAccent, 
        // Make the text in the top bar white
        foregroundColor: Colors.white, 
      ),
      
      // 13. We use a 'Column' to stack items from the top of the phone to the bottom.
      body: Column(
        children: [
          // 'SizedBox' is an invisible box we use just to add empty space! (20 pixels high)
          const SizedBox(height: 20), 

          // 14. This text shows the name of the video currently playing.
          Text(
            'Now Playing: ${_videoNames[_currentVideoIndex]}',
            style: const TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold, 
              color: Colors.white
            ),
          ),
          
          const SizedBox(height: 20), // More empty space

          // 15. Here is the video player! We make it look pretty.
          // 'Padding' adds space on the left and right so it doesn't touch the screen edges.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0), 
            // We put it inside a 'Container' so we can give it rounded corners and a shadow.
            child: Container(
              // Let's add some style to the box holding the video!
              decoration: BoxDecoration(
                color: Colors.black, // Black background for the video box
                borderRadius: BorderRadius.circular(15), // Smooth rounded corners!
                
                // Let's add a glowing purple shadow around the box to make it pop out!
                boxShadow: [ 
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withOpacity(0.4),
                    spreadRadius: 2, // How far the shadow spreads
                    blurRadius: 10,   // How blurry the shadow is
                  ),
                ],
              ),
              // This rule makes sure the video gets "cut off" at the rounded corners
              clipBehavior: Clip.hardEdge, 
              
              // This is where the actual video plays, inside our pretty box.
              child: FutureBuilder(
                future: _initializeVideoPlayerFuture,
                builder: (context, snapshot) {
                  // If the video is finished loading...
                  if (snapshot.connectionState == ConnectionState.done) {
                    return AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    );
                  } else {
                    // While loading, we show a purple spinning circle in a nice tall box.
                    return const SizedBox(
                      height: 250, 
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.deepPurpleAccent),
                      )
                    );
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 30),

          // 16. This is the big Play/Pause button below the video.
          // 'FloatingActionButton.extended' makes a wide button with text and an icon.
          FloatingActionButton.extended(
            onPressed: () {
              // When pressed, check: is it playing? Then pause! Else, play!
              setState(() {
                if (_controller.value.isPlaying) {
                  _controller.pause();
                } else {
                  _controller.play();
                }
              });
            },
            backgroundColor: Colors.deepPurpleAccent,
            // The icon changes from a pause symbol to a play symbol automatically!
            icon: Icon(
              _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
            ),
            label: Text(
              _controller.value.isPlaying ? 'Pause' : 'Play',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),

          // 'Spacer' is a magic widget that takes up all remaining empty space.
          // This pushes our video selection buttons all the way to the bottom!
          const Spacer(), 

          // 17. These are the buttons to switch between videos.
          const Text(
            'Choose a video:',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          const SizedBox(height: 10),
          
          // 'Row' puts things side-by-side (horizontally)
          Row(
            // This spaces our 3 buttons equally across the screen
            mainAxisAlignment: MainAxisAlignment.spaceEvenly, 
            children: [
              // We call our helper function (created at the bottom) to draw these buttons!
              _buildVideoButton(index: 0), // Button for Butterfly
              _buildVideoButton(index: 1), // Button for Elephants Dream
              _buildVideoButton(index: 2), // Button for Big Buck Bunny
            ],
          ),
          
          const SizedBox(height: 40), // Empty space at the very bottom of the screen
        ],
      ),
    );
  }

  // 18. HELPER FUNCTION: Making 3 identical buttons in code would look very messy.
  // So, we created this small helper function that builds a nice colored button for us.
  Widget _buildVideoButton({required int index}) {
    // Is this button for the video we are watching right now? (True or False)
    bool isPlaying = (_currentVideoIndex == index);

    return ElevatedButton(
      onPressed: () {
        // When pushed, tell our app to switch to this video!
        _changeVideo(index);
      },
      style: ElevatedButton.styleFrom(
        // If it's the currently playing video, make the button purple to highlight it.
        // If it's a different video, make the button dark grey.
        backgroundColor: isPlaying ? Colors.deepPurpleAccent : Colors.grey[800],
        foregroundColor: Colors.white, // Text color
      ),
      // Put the name of the video inside the button
      child: Text(_videoNames[index]), 
    );
  }
}
