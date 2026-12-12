"""Joins tool/shots/newsflow/*.png (tool/news_flow_shots.dart) into
assets/brand/review/news-flow.png: the news flow prototype on five phones."""

# The phone frame and the sheet of tool/today_all.py, pointed at our shots.
src = open('tool/today_all.py').read().split('SOLO = [')[0]
src = src.replace("D = 'tool/shots/todayall/'", "D = 'tool/shots/newsflow/'")
ns = {}
exec(src, ns)

SHOTS = [
    ('explore', '1  Explore', 'a compact News row to swipe'),
    ('story', '2  A story', 'Overview / Simply / Two sides'),
    ('story2', '3  Further down', 'timeline, sources, Less / More'),
    ('today', '4  All of today', 'the lead, then a row per desk'),
    ('desk', '5  One desk', 'Economy today, every story'),
]
ns['sheet'](SHOTS, 'assets/brand/review/news-flow.png', 5)
