# Flutter UI

This UI is meant to be used with the back end repository I made at https://github.com/JoshReyes/golang_backend.

This is a simple app where you can add books (providing their title and author), and see a list of all books added.

The app also features a login and user registration page.

## Using this App

### Prerequisites

- Flutter 3.41.9

### Startup Instructions

1. Copy the `.env.example` file into `.env`. For the sake of this demonstration, you can use the following values:

```
X-API-Key=EnKWUPUVtRSPKm0qBzfqbfXYE4lMA+ZBWlZUe13CH14=
```

2. Run `flutter pub get`

3. Run `flutter run`. For me, it asks whether I want to run the app in Windows, Chrome, or Edge. I have so far only tested using Windows.

## To Do / Room for Improvement

- Have a less boring demo app.

- Include functionality to view a specific book, including who uploaded it.

- Include functionality to delete a specific book.

- Force redirect to login page if user attempts to access a page without a valid token.

- General cleanup of boilerplate code that came with the template.
