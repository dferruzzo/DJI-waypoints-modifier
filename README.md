# README

This repository contains code and resources for the project *KMZ Waypoint format* manipulation for DJI drones.

## Overview

The KMZ Waypoint format is used to define waypoints for DJI drones. This project provides tools and scripts to modify the way in which DJI mini 4 pro drones handle the path between waypoints, specifically changing the default curved path to a straight-line path, suitable for photogrametry.

The KMZ file is a compressed file, so the first step is to temporarily change the file extension from `.kmz` to `.zip`. After unzipping, you will find a `wpmz` folder that contains:

* `template.kml` file
* `waylines.wpml` file

## Modifying Waypoint Paths

Here, I'm following the instructions from: [Youtube video](https://www.youtube.com/watch?v=hl8TKK_p_CU&list=PLy8JHAZrATpIQQfX1rjJYviJRp-d-4ffI&index=2).

[DJI Developer Documentation](https://developer.dji.com/doc/cloud-api-tutorial/en/api-reference/dji-wpml/common-element.html), you have to login.

In the wpml file:

1. Use Straight Lines: change `<wpml:useStraightLine>0</wpml:useStraightLine>` to `<wpml:useStraightLine>1</wpml:useStraightLine>`. This change will instruct the drone to use straight lines between waypoints instead of curved paths.
2. Waypoint Turn Parameter: set `<wpml:waypointTurnMode>toPointAndStopWithDiscontinuityCurvature</wpml:waypointTurnMode>`. This parameter will ensure that the drone points towards the next waypoint and stops at each waypoint, which is essential for photogrammetry to capture clear images.
3. Heading mode: set `<wpml:waypointHeadingMode>followWayline</wpml:waypointHeadingMode>`. This setting will make the drone adjust its heading to follow the direction of the waypoint line.

## The algorith

1. Look for a kmz file (just one to be processed by now). 
    - If there is one, show the name and aks the user if they want to process it.
    - If not, show an error and exit.
2. Change the file extension from kmz to zip and unzip it.
3. Look for the wpml file inside the unzipped folder.
4. Modify the wpml file according to the instructions above.
5. Zip the folder back and change the extension back to kmz.
6. Delete the unzipped folder.

## Usage

To use the script, simply run it in the terminal. It will automatically look for a `.kmz` file in the current directory and prompt you to process it. Follow the on-screen instructions to complete the modification of the waypoint paths.

## Important

In the DJI RC controller, when visualizing the waypoints file, do not save the file when exit the screen.
