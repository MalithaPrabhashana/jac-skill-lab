# Trip Planner

A personal trip planning app where you can manage places, roads between them, and find the shortest route between any two locations.

## Features

- **User Authentication**: Sign up and log in to keep your personal trip map
- **Places Management**: Add, view, and delete places you want to visit
- **Roads**: Create connections between places with distances
- **Route Finding**: Find the shortest route between any two places using Dijkstra's algorithm
  - Shows the complete path of stops in order
  - Displays the total distance

## Running the App

```bash
jac check .    # Verify the code
jac build      # Build the app
jac run main.jac  # Start the server at http://localhost:8000
```

The app will be available at `http://localhost:8000/` with:
- **Login page** at `/login` - Sign up or log in with your credentials
- **Main app** at `/` - Requires authentication, shows your personal trip planner

## Architecture

- **Backend**: Jac graph-based data model with per-user storage
  - `Place` nodes represent locations
  - `Road` edges connect places with distances
  - Dijkstra's algorithm for shortest path finding

- **Frontend**: Multi-page Jac web app with authentication
  - Pages-based routing (pages/layout.jac, pages/login.jac, pages/(auth)/index.jac)
  - Responsive layout with forms for adding places/roads
  - Real-time route calculation

## API Endpoints (Protected)

All endpoints require authentication:
- `add_place(name, description)` - Create a new place
- `list_places()` - Get all your places
- `add_road(from_id, to_id, distance)` - Create a road between two places
- `list_roads()` - Get all your roads
- `remove_place(place_id)` - Delete a place
- `remove_road(from_id, to_id)` - Delete a road
- `find_route(from_id, to_id)` - Find shortest route and distance
