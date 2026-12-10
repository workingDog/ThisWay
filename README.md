#  ThisWay

A simple map app that helps you find your way with a large arrow pointing towards your chosen destination, along with quick place searches.

This **code experiment** started with a simple idea: displaying an arrow and a walking route on a map. It has since evolved to include favorites, walking, driving and cycling modes, with more features to come.


### Work in progress


## How to use

Search for a place using the search field, then tap a result to display it on the map along with its walking, driving or cycling route.

<img src="Pictures/symbols/microphone.png" width="24">

You can also **speak your search** term by tapping the <img src="Pictures/symbols/microphone.png" width="14"> icon, then tapping it again when you have finished speaking. (Available only on real iOS devices.)

<img src="Pictures/symbols/heart.fill.png" width="24">

Tap the <img src="Pictures/symbols/heart.fill.png" width="14"> to browse your favorite places and display one on the map. Tap the <img src="Pictures/symbols/heart.text.clipboard.png" width="14"> icon to add a new favorite place using “latitude,longitude” coordinates from the clipboard. Tap the <img src="Pictures/symbols/plus.png" width="14"> button to add a new place.

<img src="Pictures/symbols/map.png" width="24">

To view the map without a selected destination, tap the <img src="Pictures/symbols/map.png" width="14"> icon. While the map is displayed, tap the <img src="Pictures/symbols/map.png" width="14"> icon again to switch to a <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> icon. This allows you to add a new place at your desired location.

<img src="Pictures/symbols/mappin.and.ellips.png" width="24">

Tap the toolbar <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> icon again to resume normal map interaction. Once a place has been added (only one place can be added at a time), the <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> icon also serves as the dragging function for repositioning that place.

<img src="Pictures/symbols/gear.png" width="24">

Open Settings using the <img src="Pictures/symbols/gear.png" width="14"> icon to adjust various options, including the search radius.

Note that places found through searches, as well as selected destinations, will be ignored and not displayed on the map if they are beyond the configured search radius.

<img src="Pictures/symbols/house.fill.png" width="24">

Tap the <img src="Pictures/symbols/house.fill.png" width="14"> icon on the map panel to view the route back home. This home location can be set in the **Settings** and will appear in the **Favorites** list. **Home** is simply a place you want to come back to, from your current location.

Turn on the <img src="Pictures/symbols/speaker.wave.3.png" width="14"> to hear directions.

Tap the destination <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> to popup a dialogue. Then tap on the green **heart** to turn this location favorite on/off, the place will be removed from the **Favorites** list when favorite is off.

While the map is showing, tap the <img src="Pictures/symbols/map.png" width="14"> icon, it turns into a <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> icon. This allow to drag the  place to a new location. Tap the toolbar <img src="Pictures/symbols/mappin.and.ellips.png" width="14"> again to resume normal map interaction.

Similarly, tap the <img src="Pictures/symbols/binoculars.png" width="14"> icon to explore the area around your destination using the map lookaround feature. 

From the **bottom toolbar** , select the transport mode, **walking, driving or cycling**, or no mode <img src="Pictures/symbols/location.circle.png" width="14">.
  


<p float="left">
  <img src="Pictures/s1.png" width="200" height="400" />
  <img src="Pictures/s6.png" width="200" height="400" />
  <img src="Pictures/s2.png" width="200" height="400" />
  <img src="Pictures/s3.png" width="200" height="400" />
  <img src="Pictures/s4.png" width="200" height="400" /> 
  <img src="Pictures/s5.png" width="200" height="400" />  
</p>


### Dependencies

-   [SwiftyH3](https://github.com/pawelmajcher/SwiftyH3) "The Swifty way to use [Uber's H3 geospatial indexing system](https://h3geo.org/)" 


### Requirements

For Mac, iPad and iPhone, iOS-27+

