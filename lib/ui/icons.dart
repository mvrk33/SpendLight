import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'surfaces.dart';

/// The icons of the app. Each is a line on a square of 24, and most have a part
/// that is lightly filled.
///
/// They are written as SVG paths, so that they can be compared with the design
/// and drawn in any program.
enum AppIcon {
  // Categories and bills.
  basket(
    'M3 10h18M4.5 10l1.6 8.2a2 2 0 0 0 2 1.8h7.8a2 2 0 0 0 2-1.8'
    'L19.5 10M8 10l3-6M16 10l-3-6M10 13.5v3M14 13.5v3',
    fill: 'M4.5 10h15l-1.6 8.2a2 2 0 0 1-2 1.8H8.1a2 2 0 0 1-2-1.8z',
  ),
  fork(
    'M8 3.5v17M5 3.5v4.5a3 3 0 0 0 6 0V3.5M15 20.5v-17'
    'c2.5 1 3.5 4 3.5 8.5H15',
    fill: 'M15 3.5c2.5 1 3.5 4 3.5 7.5H15z',
  ),
  cup(
    'M5 9h11v6a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4zM16 10.5h1.5'
    'a2.5 2.5 0 0 1 0 5H16M8.5 3.5v2.5M12.5 3.5v2.5',
    fill: 'M5 9h11v6a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4z',
  ),
  bus(
    'M7 4h10a2 2 0 0 1 2 2v11H5V6a2 2 0 0 1 2-2zM5 12h14M7.5 17v2.5'
    'M16.5 17v2.5M8.3 14.6h.01M15.7 14.6h.01',
    fill: 'M5 4.5h14V12H5z',
  ),
  car(
    'M4 13l1.8-5.5A2 2 0 0 1 7.7 6h8.6a2 2 0 0 1 1.9 1.5L20 13M4 13h16'
    'v5H4zM6 18v1.8M18 18v1.8M7.5 15.5h.01M16.5 15.5h.01',
    fill: 'M4 13l1.8-5.5A2 2 0 0 1 7.7 6h8.6a2 2 0 0 1 1.9 1.5L20 13v5H4z',
  ),
  pump(
    'M5 20V6a1.5 1.5 0 0 1 1.5-1.5h6A1.5 1.5 0 0 1 14 6v14M3.5 20h12'
    'M5 10.5h9M14 13h1.3a1.5 1.5 0 0 1 1.5 1.5v2.2a1.6 1.6 0 0 0 3.2 0'
    'V9.6L17 6.6',
    fill: 'M5 10.5h9V20H5z',
  ),
  plane(
    'M20.5 12c0-1-1.2-1.5-2.6-1.5h-3.6L10 4H7.8l2.2 6.5H6.4L4.5 8.2H3'
    'L4.2 12L3 15.8h1.5l1.9-2.3H10L7.8 20H10l4.3-6.5h3.6'
    'c1.4 0 2.6-.5 2.6-1.5z',
  ),
  bag(
    'M5.5 8h13l1 12h-15zM9 10.5V7a3 3 0 0 1 6 0v3.5',
    fill: 'M5.5 8h13l1 12h-15z',
  ),
  shirt.filled(
    'M9 4.5L3.8 7.2l1.7 4L8 10.4V20h8v-9.6l2.5 .8l1.7-4L15 4.5'
    'a3 3 0 0 1-6 0z',
  ),
  home(
    'M3.5 12L12 4.2L20.5 12M5.7 10.2V20h12.6v-9.8M10 20v-5h4v5',
    fill: 'M5.5 10.5L12 4.5l6.5 6V20h-13z',
  ),
  bolt.filled('M13 3L5.5 13.5H11L10 21l8-11h-5.5z'),
  wifi(
    'M3.5 9.5a12.2 12.2 0 0 1 17 0M6 12.7a8.6 8.6 0 0 1 12 0M8.6 15.7'
    'a5 5 0 0 1 6.8 0M12 19h.01',
    fill: 'M8.5 15.5a5 5 0 0 1 7 0L12 19z',
  ),
  phone(
    'M8.5 3h7A1.5 1.5 0 0 1 17 4.5v15a1.5 1.5 0 0 1-1.5 1.5h-7'
    'A1.5 1.5 0 0 1 7 19.5v-15A1.5 1.5 0 0 1 8.5 3zM10.8 18h2.4',
    fill: 'M7 3h10v18H7z',
  ),
  heart(
    'M12 20C12 20 4 15.2 4 9.5A4.3 4.3 0 0 1 12 7.3'
    'A4.3 4.3 0 0 1 20 9.5C20 15.2 12 20 12 20zM12 10.3v4.4M9.8 12.5'
    'h4.4',
    fill:
        'M12 20C12 20 4 15.2 4 9.5A4.3 4.3 0 0 1 12 7.3'
        'A4.3 4.3 0 0 1 20 9.5C20 15.2 12 20 12 20z',
  ),
  dumbbell(
    'M5 7.5h3.5v9H5zM15.5 7.5H19v9h-3.5zM8.5 12h7M2.5 10.5v3M21.5 10.5'
    'v3',
    fill: 'M5 7.5h3.5v9H5zM15.5 7.5H19v9h-3.5z',
  ),
  cap(
    'M12 5L2.8 9.5L12 14l9.2-4.5zM6.5 11.5V16c1.5 1.6 3.3 2.3 5.5 2.3'
    'c2.2 0 4-.7 5.5-2.3v-4.5M21.2 9.5V15',
    fill: 'M12 5L2.8 9.5L12 14l9.2-4.5z',
  ),
  baby(
    'M12 20a7 7 0 1 0 0-14a7 7 0 0 0 0 14zM5.2 11.3a2 2 0 1 0 0 3.5'
    'M18.8 11.3a2 2 0 1 1 0 3.5M12 6c-.9-1.3-.3-2.7 1.3-2.7M9.6 12h.01'
    'M14.4 12h.01M9.7 15.2a3.3 3.3 0 0 0 4.6 0',
    fill: 'M12 20a7 7 0 1 0 0-14a7 7 0 0 0 0 14z',
  ),
  paw(
    'M12 12c-2.5 0-5 2.6-5 5c0 1.7 1.2 2.7 2.7 2.7c1 0 1.4-.4 2.3-.4'
    'c.9 0 1.3 .4 2.3 .4c1.5 0 2.7-1 2.7-2.7c0-2.4-2.5-5-5-5zM4.9 12.6'
    'a1.6 1.9 0 1 0 0-3.8a1.6 1.9 0 0 0 0 3.8zM9.2 8'
    'a1.6 1.9 0 1 0 0-3.8a1.6 1.9 0 0 0 0 3.8zM14.8 8'
    'a1.6 1.9 0 1 0 0-3.8a1.6 1.9 0 0 0 0 3.8zM19.1 12.6'
    'a1.6 1.9 0 1 0 0-3.8a1.6 1.9 0 0 0 0 3.8z',
    fill:
        'M12 12c-2.5 0-5 2.6-5 5c0 1.7 1.2 2.7 2.7 2.7c1 0 1.4-.4 2.3-.4'
        'c.9 0 1.3 .4 2.3 .4c1.5 0 2.7-1 2.7-2.7c0-2.4-2.5-5-5-5z',
  ),
  people(
    'M9 11a3.3 3.3 0 1 0 0-6.6A3.3 3.3 0 0 0 9 11zM3.3 19.5'
    'a5.7 5.7 0 0 1 11.4 0M15.5 4.8a3.3 3.3 0 0 1 0 5.9M17 14.3'
    'a5.7 5.7 0 0 1 3.7 5.2',
    fill: 'M3.5 19a5.5 5.5 0 0 1 11 0z',
  ),
  gift(
    'M4 8.5h16V12H4zM5.5 12v8h13v-8M12 8.5V20M12 8.5'
    'C9 8.5 7.5 7.3 7.5 5.8C7.5 4.3 9 3.7 10 4.3c1.3 .7 2 2.5 2 4.2'
    'c0-1.7 .7-3.5 2-4.2c1-.6 2.5 0 2.5 1.5C16.5 7.3 15 8.5 12 8.5z',
    fill: 'M5 12h14v8H5z',
  ),
  giving(
    'M13 11.8C9.8 9.7 8.5 8.1 8.5 6.2A2.45 2.45 0 0 1 13 5'
    'a2.45 2.45 0 0 1 4.5 1.2c0 1.9-1.3 3.5-4.5 5.6zM3.5 14v6M3.5 14.8'
    'h3.3c1.4 0 2.4 .4 3.4 1.2h2.6a1.5 1.5 0 0 1 0 3h-3M14 18.2l4.3-2.3'
    'a1.5 1.5 0 0 1 1.5 2.6l-4.6 2.6c-.8 .4-1.6 .5-2.5 .3L6.8 19.4H3.5',
    fill:
        'M13 11.8C9.8 9.7 8.5 8.1 8.5 6.2A2.45 2.45 0 0 1 13 5'
        'a2.45 2.45 0 0 1 4.5 1.2c0 1.9-1.3 3.5-4.5 5.6z',
  ),
  ticket(
    'M4 7h16v3.2a2 2 0 0 0 0 3.6V17H4v-3.2a2 2 0 0 0 0-3.6zM14.5 7v1.6'
    'M14.5 11.2v1.6M14.5 15.4V17',
    fill: 'M4 7h16v3.2a2 2 0 0 0 0 3.6V17H4v-3.2a2 2 0 0 0 0-3.6z',
  ),
  gamepad(
    'M7.5 7h9a4.5 4.5 0 0 1 4.4 3.6l.7 3.9a2.5 2.5 0 0 1-4.3 2.2'
    'L15.5 15h-7l-1.8 1.7a2.5 2.5 0 0 1-4.3-2.2l.7-3.9'
    'A4.5 4.5 0 0 1 7.5 7zM8.5 9.6v3M7 11.1h3M14.5 12.1h.01M16.8 10.1'
    'h.01',
    fill:
        'M7.5 7h9a4.5 4.5 0 0 1 4.4 3.6l.7 3.9a2.5 2.5 0 0 1-4.3 2.2'
        'L15.5 15h-7l-1.8 1.7a2.5 2.5 0 0 1-4.3-2.2l.7-3.9'
        'A4.5 4.5 0 0 1 7.5 7z',
  ),
  subscriptions(
    'M5.5 9.5h13A1.5 1.5 0 0 1 20 11v7.5a1.5 1.5 0 0 1-1.5 1.5h-13'
    'A1.5 1.5 0 0 1 4 18.5V11a1.5 1.5 0 0 1 1.5-1.5zM10.5 12.7v4.1'
    'l3.5-2.05zM6 6.6h12M8.2 3.7h7.6',
    fill: 'M4 9.5h16V20H4z',
  ),
  bank(
    'M4 9.5L12 4l8 5.5zM6.5 12.5V17M10.2 12.5V17M13.8 12.5V17M17.5 12.5'
    'V17M4 20h16',
    fill: 'M4 9.5L12 4l8 5.5z',
  ),
  briefcase(
    'M5 8h14a1.5 1.5 0 0 1 1.5 1.5V18a1.5 1.5 0 0 1-1.5 1.5H5'
    'A1.5 1.5 0 0 1 3.5 18V9.5A1.5 1.5 0 0 1 5 8zM9 8V6'
    'a1.5 1.5 0 0 1 1.5-1.5h3A1.5 1.5 0 0 1 15 6v2M3.5 12.5'
    'c5.5 2 11.5 2 17 0M12 13.5v1.7',
    fill: 'M3.5 8h17v4.5c-5.5 2-11.5 2-17 0z',
  ),
  cash(
    'M3.5 6.5h17v11h-17zM12 14.5a2.5 2.5 0 1 0 0-5a2.5 2.5 0 0 0 0 5z'
    'M6.5 9.5v.01M17.5 14.5v.01',
    fill: 'M3.5 6.5h17v11h-17z',
  ),
  card(
    'M5 6h14a1.5 1.5 0 0 1 1.5 1.5v9A1.5 1.5 0 0 1 19 18H5'
    'a1.5 1.5 0 0 1-1.5-1.5v-9A1.5 1.5 0 0 1 5 6zM3.5 10h17M7 14.5h3',
    fill: 'M3.5 9.5h17V18h-17z',
  ),
  wallet(
    'M18 8V5.5H6A2 2 0 0 0 6 9.5M4 7.5V17a2 2 0 0 0 2 2h14V9.5H6'
    'M16.5 14.2h.01',
    fill: 'M4 8h16v11H4z',
  ),
  dots('M6 12h.01M12 12h.01M18 12h.01', stroke: 3),

  // Goals.
  wrench.filled(
    'M17.9 4.3L15 7.2l.4 1.4l1.4 .4l2.9-2.9A4.9 4.9 0 0 1 13.2 12.9'
    'L7.9 18.2A1.5 1.5 0 0 1 5.8 16.1L11.1 10.8A4.9 4.9 0 0 1 17.9 4.3z',
  ),
  star.filled(
    'M12 4L14.29 9.44L20.18 9.94L15.71 13.81L17.05 19.56L12 16.5'
    'L6.95 19.56L8.29 13.81L3.82 9.94L9.71 9.44z',
  ),
  umbrella(
    'M12 3.5V2.8M3.5 12a8.5 8.5 0 0 1 17 0zM12 12v6.5'
    'a2.3 2.3 0 0 0 4.5 .5',
    fill: 'M3.5 12a8.5 8.5 0 0 1 17 0z',
  ),
  repeat(
    'M4.4 11.2a7.7 7.7 0 0 1 13.2-4.5L19.6 8.8M19.6 4.8v4h-4M19.6 12.8'
    'a7.7 7.7 0 0 1-13.2 4.5L4.4 15.2M4.4 19.2v-4h4',
  ),

  // The bar and the pages.
  gauge('M6.2 18.5a8.5 8.5 0 1 1 11.6 0M12 13.5l3-3.5'),
  flag('M6 21V4.5M6 5h12l-2.5 4L18 13H6', fill: 'M6 5h12l-2.5 4L18 13H6z'),
  bars('M6 20v-6M12 20V5M18 20v-9', stroke: 3.2),
  receipt(
    'M6 4h12v16l-2-1.4l-2 1.4l-2-1.4l-2 1.4l-2-1.4l-2 1.4zM9.5 8.5h5'
    'M9.5 12.5h5',
    fill: 'M6 4h12v16l-2-1.4l-2 1.4l-2-1.4l-2 1.4l-2-1.4l-2 1.4z',
  ),
  history('M4.4 12.5a7.6 7.6 0 1 0 2.2-5.7L4.4 9M4.4 5v4h4M12 8.5v4l2.7 1.7'),
  gear(
    'M10.24 5.43L10.5 3.02L13.5 3.02L13.76 5.43L15.4 6.11L17.28 4.59'
    'L19.41 6.72L17.89 8.6L18.57 10.24L20.98 10.5L20.98 13.5'
    'L18.57 13.76L17.89 15.4L19.41 17.28L17.28 19.41L15.4 17.89'
    'L13.76 18.57L13.5 20.98L10.5 20.98L10.24 18.57L8.6 17.89'
    'L6.72 19.41L4.59 17.28L6.11 15.4L5.43 13.76L3.02 13.5L3.02 10.5'
    'L5.43 10.24L6.11 8.6L4.59 6.72L6.72 4.59L8.6 6.11zM12 14.8'
    'a2.8 2.8 0 1 0 0-5.6a2.8 2.8 0 0 0 0 5.6z',
    fill:
        'M10.24 5.43L10.5 3.02L13.5 3.02L13.76 5.43L15.4 6.11L17.28 4.59'
        'L19.41 6.72L17.89 8.6L18.57 10.24L20.98 10.5L20.98 13.5'
        'L18.57 13.76L17.89 15.4L19.41 17.28L17.28 19.41L15.4 17.89'
        'L13.76 18.57L13.5 20.98L10.5 20.98L10.24 18.57L8.6 17.89'
        'L6.72 19.41L4.59 17.28L6.11 15.4L5.43 13.76L3.02 13.5L3.02 10.5'
        'L5.43 10.24L6.11 8.6L4.59 6.72L6.72 4.59L8.6 6.11z',
  ),
  list(
    'M8.5 7H20M8.5 12H20M8.5 17H20M4.5 7h.01M4.5 12h.01M4.5 17h.01',
    isMirrored: true,
  ),
  search('M11 17.5a6.5 6.5 0 1 0 0-13a6.5 6.5 0 0 0 0 13zM16 16l4 4'),
  table(
    'M5.5 5h13A1.5 1.5 0 0 1 20 6.5v11a1.5 1.5 0 0 1-1.5 1.5h-13'
    'A1.5 1.5 0 0 1 4 17.5v-11A1.5 1.5 0 0 1 5.5 5zM4 10h16M4 14.5h16'
    'M10 10v9',
    fill: 'M4 5h16v5H4z',
  ),
  calendar(
    'M5.5 5.5h13A1.5 1.5 0 0 1 20 7v11.5a1.5 1.5 0 0 1-1.5 1.5h-13'
    'A1.5 1.5 0 0 1 4 18.5V7a1.5 1.5 0 0 1 1.5-1.5zM4 10h16M8.5 3.5v3.5'
    'M15.5 3.5v3.5',
    fill: 'M4 6h16v4H4z',
  ),
  grid(
    'M4.5 4.5h6v6h-6zM13.5 4.5h6v6h-6zM4.5 13.5h6v6h-6zM13.5 13.5h6v6'
    'h-6z',
    fill: 'M4.5 4.5h6v6h-6z',
  ),
  bell(
    'M6 16.5c1-1.2 1.2-3 1.2-5.5a4.8 4.8 0 0 1 9.6 0'
    'c0 2.5 .2 4.3 1.2 5.5zM10.3 19.5h3.4M12 4.5V6',
    fill:
        'M6 16.5c1-1.2 1.2-3 1.2-5.5a4.8 4.8 0 0 1 9.6 0'
        'c0 2.5 .2 4.3 1.2 5.5z',
  ),
  bulb(
    'M9 16.5V14a5.5 5.5 0 1 1 6 0v2.5zM10 19.8h4',
    fill: 'M12 4a5.5 5.5 0 0 0-3 10v2.5h6V14a5.5 5.5 0 0 0-3-10z',
  ),
  lock(
    'M7 10.5h10a1.5 1.5 0 0 1 1.5 1.5v6.5A1.5 1.5 0 0 1 17 20H7'
    'a1.5 1.5 0 0 1-1.5-1.5V12A1.5 1.5 0 0 1 7 10.5zM8.3 10.5V7.7'
    'a3.7 3.7 0 0 1 7.4 0v2.8',
    fill: 'M5.5 10.5h13V20h-13z',
  ),
  fingerprint(
    'M6.5 18.5c1-2 1.3-4 1.3-6.3a4.2 4.2 0 0 1 8.4 0c0 1 0 2-.1 3M12 12'
    'c0 3.5-.6 6-2 8.5M15.7 18c-.2 1-.5 2-.8 2.8M4.5 15c.4-1 .5-2 .5-3'
    'a7 7 0 0 1 11.5-5.3M18.4 9.5c.5 1 .7 2 .7 3.2c0 1.3 0 2.5-.2 3.8',
  ),
  eye(
    'M3.2 12C4.5 9.5 7.5 6.2 12 6.2C16.5 6.2 19.5 9.5 20.8 12'
    'C19.5 14.5 16.5 17.8 12 17.8C7.5 17.8 4.5 14.5 3.2 12zM12 14.8'
    'a2.8 2.8 0 1 0 0-5.6a2.8 2.8 0 0 0 0 5.6z',
    fill: 'M12 14.8a2.8 2.8 0 1 0 0-5.6a2.8 2.8 0 0 0 0 5.6z',
  ),
  eyeOff(
    'M4 4l16 16M9.5 6.5A9.8 9.8 0 0 1 12 6.2c4.5 0 7.5 3.3 8.8 5.8'
    'c-.5 1-1.3 2.1-2.4 3.1M14.2 14.3A3 3 0 0 1 9.8 10M6.8 7.9'
    'A12 12 0 0 0 3.2 12c1.3 2.5 4.3 5.8 8.8 5.8c1.3 0 2.4-.3 3.4-.7',
  ),
  contrast(
    'M12 20a8 8 0 1 0 0-16a8 8 0 0 0 0 16zM12 4v16',
    fill: 'M12 4a8 8 0 0 1 0 16z',
  ),
  sliders(
    'M4 7.5h8M17 7.5h3M4 16.5h3M12 16.5h8M14.5 10a2.5 2.5 0 1 0 0-5'
    'a2.5 2.5 0 0 0 0 5zM9.5 19a2.5 2.5 0 1 0 0-5a2.5 2.5 0 0 0 0 5z',
  ),
  download(
    'M12 4v9.5M8.5 10.2L12 13.7l3.5-3.5M5 14v3.5A1.5 1.5 0 0 0 6.5 19'
    'h11a1.5 1.5 0 0 0 1.5-1.5V14',
    fill: 'M5 13h14v6H5z',
  ),
  upload(
    'M12 13.7V4.2M8.5 7.7L12 4.2l3.5 3.5M5 14v3.5A1.5 1.5 0 0 0 6.5 19'
    'h11a1.5 1.5 0 0 0 1.5-1.5V14',
    fill: 'M5 13h14v6H5z',
  ),
  cloud.filled(
    'M7.5 18.5a4 4 0 0 1-.5-7.97a5.4 5.4 0 0 1 10.4 1.17'
    'a3.42 3.42 0 0 1-.4 6.8z',
  ),
  cloudOff(
    'M4 4l16 16M7.2 10.5a4 4 0 0 0 .3 8H18M10.3 7a5.4 5.4 0 0 1 7.1 4.7'
    'a3.42 3.42 0 0 1 2.9 4.5',
  ),

  // Buttons and small signs.
  back('M20 12H4.5M11 5.5L4.5 12l6.5 6.5', isMirrored: true),
  previous('M14.5 6l-6 6l6 6', isMirrored: true),
  next('M9.5 6l6 6l-6 6', isMirrored: true),
  down('M7 10l5 5l5-5'),
  up('M12 19V6M6.5 11.5L12 6l5.5 5.5'),
  incoming('M17.5 6.5L7 17M7 8.5V17h8.5'),
  undo(
    'M8.5 5.5L4.5 9.5l4 4M4.5 9.5H14.5a4.5 4.5 0 0 1 0 9H10',
    isMirrored: true,
  ),
  plus('M12 5v14M5 12h14'),
  minus('M5 12h14'),
  check('M5.5 12.5l4.3 4.3L18.5 8'),
  close('M6 6l12 12M18 6L6 18'),
  pencil(
    'M5 19l.8-3.8L16 5a1.8 1.8 0 0 1 2.6 0l.4 .4a1.8 1.8 0 0 1 0 2.6'
    'L8.8 18.2z',
  ),
  backspace(
    'M9 5.5h9.5A1.5 1.5 0 0 1 20 7v10a1.5 1.5 0 0 1-1.5 1.5H9L3 12z'
    'M11.3 9.5l5 5M16.3 9.5l-5 5',
    fill: 'M9 5.5h11v13H9l-6-6.5z',
    isMirrored: true,
  ),
  more('M12 6h.01M12 12h.01M12 18h.01', stroke: 3),
  grip('M9 7h.01M15 7h.01M9 12h.01M15 12h.01M9 17h.01M15 17h.01', stroke: 3),
  openLink(
    'M10.5 5.5h-4A1.5 1.5 0 0 0 5 7v10.5A1.5 1.5 0 0 0 6.5 19H17'
    'a1.5 1.5 0 0 0 1.5-1.5v-4M14 5h5v5M19 5l-8 8',
  );

  const AppIcon(
    this.line, {
    this.fill,
    this.stroke = 1.8,
    this.isMirrored = false,
  });

  /// The whole shape is lightly filled.
  const AppIcon.filled(String line) : this(line, fill: line);

  final String line;
  final String? fill;

  /// How thick the line is, on a square of 24.
  final double stroke;

  /// Points the other way where people read from right to left.
  final bool isMirrored;
}

/// Draws an [AppIcon] the way [Icon] draws the ones of Material: where nothing
/// else is given, size and colour come from the button or tile around it.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.icon, {
    this.size,
    this.color,
    this.stroke,
    this.label,
    super.key,
  });

  final AppIcon icon;
  final double? size;
  final Color? color;

  /// Another thickness of the line, on a square of 24.
  final double? stroke;

  /// For screen readers. Leave it out where the same is said in words.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final around = IconTheme.of(context);
    final size = this.size ?? around.size ?? 24;
    final color = this.color ?? around.color ?? Palette.of(context).ink;
    final picture = CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(
        icon,
        size: size,
        color: color.withValues(alpha: color.a * (around.opacity ?? 1)),
        stroke: stroke ?? icon.stroke,
        isMirrored:
            icon.isMirrored && Directionality.of(context) == TextDirection.rtl,
      ),
    );
    return label == null
        ? picture
        : Semantics(label: label, image: true, child: picture);
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(
    this.icon, {
    required this.size,
    required this.color,
    required this.stroke,
    required this.isMirrored,
  });

  final AppIcon icon;
  final double size;
  final Color color;
  final double stroke;
  final bool isMirrored;

  /// Read once, because the same few icons stand in every row of a list.
  static final _paths = <String, Path>{};

  static Path _path(String data) => _paths[data] ??= pathFrom(data);

  @override
  void paint(Canvas canvas, Size room) {
    // A button may give more room than the icon needs.
    canvas.translate((room.width - size) / 2, (room.height - size) / 2);
    canvas.scale(size / 24);
    if (isMirrored) {
      canvas.translate(24, 0);
      canvas.scale(-1, 1);
    }
    if (icon.fill case final fill?) {
      canvas.drawPath(
        _path(fill),
        Paint()..color = color.withValues(alpha: color.a * 0.24),
      );
    }
    canvas.drawPath(
      _path(icon.line),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon ||
      old.size != size ||
      old.color != color ||
      old.stroke != stroke ||
      old.isMirrored != isMirrored;
}

/// Reads the part of the SVG path language that the icons use. Every letter is
/// followed by the numbers of exactly one step.
@visibleForTesting
Path pathFrom(String data) {
  final path = Path();
  var start = Offset.zero;
  var at = Offset.zero;
  for (final step in RegExp('([a-zA-Z])([^a-zA-Z]*)').allMatches(data)) {
    final letter = step[1]!;
    final n = [
      for (final number in RegExp(r'-?(\d+\.?\d*|\.\d+)').allMatches(step[2]!))
        double.parse(number[0]!),
    ];
    final from = letter == letter.toLowerCase() ? at : Offset.zero;
    Offset point(int first) => from + Offset(n[first], n[first + 1]);
    switch (letter.toUpperCase()) {
      case 'M':
        at = start = point(0);
        path.moveTo(at.dx, at.dy);
      case 'L':
        at = point(0);
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(from.dx + n[0], at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, from.dy + n[0]);
        path.lineTo(at.dx, at.dy);
      case 'C':
        final a = point(0), b = point(2);
        at = point(4);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, at.dx, at.dy);
      case 'A':
        at = point(5);
        path.arcToPoint(
          at,
          radius: Radius.elliptical(n[0], n[1]),
          rotation: n[2],
          largeArc: n[3] == 1,
          clockwise: n[4] == 1,
        );
      case 'Z':
        at = start;
        path.close();
      default:
        throw FormatException('No such step', letter);
    }
  }
  return path;
}

/// What the colour of a tile says. Never the only sign: the name of the category
/// always stands beside it.
enum TileTint {
  need,
  want,
  saving,

  /// Neither, such as cash.
  neutral;

  Color fill(Palette palette) => switch (this) {
    need => palette.needTile,
    want => palette.wantTile,
    saving => palette.savingTile,
    neutral => palette.field,
  };

  Color ink(Palette palette) => switch (this) {
    need => palette.needInk,
    want => palette.wantInk,
    saving => palette.savingInk,
    neutral => palette.muted,
  };
}

/// An icon on a tinted tile, for the start of a row.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {this.tint = TileTint.neutral, super.key})
    : size = 38,
      _iconSize = 22,
      _radius = Radii.iconTile;

  /// The larger one, to tap a category while adding an expense. Small phones
  /// take 42.
  const IconTile.category(
    this.icon, {
    this.tint = TileTint.neutral,
    this.size = 46,
    super.key,
  }) : _iconSize = 24,
       _radius = Radii.categoryTile;

  final AppIcon icon;
  final TileTint tint;
  final double size;
  final double _iconSize;
  final double _radius;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tint.fill(palette),
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: LineIcon(icon, size: _iconSize, color: tint.ink(palette)),
      ),
    );
  }
}

/// The tile for a category that does not exist yet.
class NewTile extends StatelessWidget {
  const NewTile({this.size = 46, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DashedEdge(palette.quiet),
        child: LineIcon(AppIcon.plus, size: 24, color: palette.muted),
      ),
    );
  }
}

class _DashedEdge extends CustomPainter {
  const _DashedEdge(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(Radii.categoryTile - 0.75),
        ),
      );
    final metric = edge.computeMetrics().single;
    // Whole dashes only, so that the last one does not touch the first.
    final count = (metric.length / 4.6).round();
    final step = metric.length / count;
    final dashes = Path();
    for (var i = 0; i < count; i++) {
      dashes.addPath(
        metric.extractPath(i * step, (i + 0.65) * step),
        Offset.zero,
      );
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_DashedEdge old) => old.color != color;
}
