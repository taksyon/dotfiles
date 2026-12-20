#!/usr/bin/env python3
# assets/calendars/astral_calendar_gen.py
"""Generate an iCalendar .ics file of astronomical events.

All events are computed locally with the astronomy-engine library
(https://github.com/cosinekitty/astronomy), so no network access is needed:
    pip install astronomy-engine

Times are accurate to about a minute and are written in UTC.
"""

import argparse
from datetime import datetime, timedelta, timezone
from os import getpid
from socket import getfqdn

import astronomy

OUTPUT_FILENAME = 'astral-calendar.ics'

TEMPLATE_CAL_HEADER = 'templates/calendar-header-US-PT.txt'
TEMPLATE_CAL_FOOTER = 'templates/calendar-footer.txt'
TEMPLATE_EVENT_HEADER = 'templates/event-header.txt'
TEMPLATE_EVENT_FOOTER = 'templates/event-footer.txt'

TIME_FORMAT = '%Y%m%dT%H%M%SZ'

MOON_QUARTERS = [
    '🌑 New Moon',
    '🌓 First Quarter',
    '🌕 Full Moon',
    '🌗 Last Quarter',
]

def to_utc_minute(astro_time):
    """Convert an astronomy.Time to a naive UTC datetime rounded to the minute."""
    dt = astro_time.Utc()
    return (dt + timedelta(seconds=30)).replace(second=0, microsecond=0)

def year_bounds(year):
    return astronomy.Time.Make(year, 1, 1, 0, 0, 0), astronomy.Time.Make(year + 1, 1, 1, 0, 0, 0)

def moon_phases(year):
    start, end = year_bounds(year)
    mq = astronomy.SearchMoonQuarter(start)
    while mq.time.ut < end.ut:
        yield {"name": MOON_QUARTERS[mq.quarter], "dt": to_utc_minute(mq.time)}
        mq = astronomy.NextMoonQuarter(mq)

def seasons(year):
    s = astronomy.Seasons(year)
    yield {"name": "🌱 Vernal Equinox", "dt": to_utc_minute(s.mar_equinox)}
    yield {"name": "☀️ Summer Solstice", "dt": to_utc_minute(s.jun_solstice)}
    yield {"name": "🍂 Autumnal Equinox", "dt": to_utc_minute(s.sep_equinox)}
    yield {"name": "❄️ Winter Solstice", "dt": to_utc_minute(s.dec_solstice)}

def earth_apsides(year):
    start, end = year_bounds(year)
    apsis = astronomy.SearchPlanetApsis(astronomy.Body.Earth, start)
    while apsis.time.ut < end.ut:
        if apsis.kind == astronomy.ApsisKind.Pericenter:
            name = "🥵 Perihelion"
        else:
            name = "🥶 Aphelion"
        yield {"name": name, "dt": to_utc_minute(apsis.time)}
        apsis = astronomy.NextPlanetApsis(astronomy.Body.Earth, apsis)

def get_events_for_year(year):
    events = [*moon_phases(year), *seasons(year), *earth_apsides(year)]
    return sorted(events, key=lambda e: e["dt"])

def generate(start_year, end_year):
    print("Generate ICS")
    dtstamp = datetime.now(timezone.utc).strftime(TIME_FORMAT)

    # Create event header.
    event_header = ''
    with open(TEMPLATE_EVENT_HEADER, encoding='utf-8') as header:
        for line in header:
            event_header += line.replace('DTSTAMP:', f'DTSTAMP:{dtstamp}')

    # Create event footer.
    with open(TEMPLATE_EVENT_FOOTER, encoding='utf-8') as footer:
        event_footer = footer.read()

    # event UID
    uid_format = 'UID:%(date)s-%(pid)d-%(seq)04d-%(lang)s@%(domain)s\n'
    uid_replace_values = {
        'date': dtstamp,
        'pid': getpid(),
        'domain': getfqdn(),
        'lang': 'en',
    }
    event_seq = 1

    with open(OUTPUT_FILENAME, 'w', newline='\r\n', encoding='utf-8') as ics:
        # Write iCalendar header
        with open(TEMPLATE_CAL_HEADER, encoding='utf-8') as calendar_header:
            for line in calendar_header:
                ics.write(line)

        # Write each iCalendar event
        for year in range(start_year, end_year + 1):
            events = get_events_for_year(year)
            for event in events:
                ics.write(f'{event_header.strip()}{event["name"]}\n')
                ics.write(uid_format % {**uid_replace_values, 'seq': event_seq})
                ics_dt = event["dt"].strftime(TIME_FORMAT)
                ics.write(f'DTSTART:{ics_dt}\n')
                ics.write(f'DTEND:{ics_dt}\n')
                ics.write(event_footer)
                event_seq += 1
            print(f"{year}: {len(events)} events")

        # Write iCalendar footer
        with open(TEMPLATE_CAL_FOOTER, encoding='utf-8') as calendar_footer:
            for line in calendar_footer:
                ics.write(line)
    print(f"ICS complete: {event_seq - 1} events written to {OUTPUT_FILENAME}")

def main():
    parser = argparse.ArgumentParser(
                    prog='astral_calendar_gen.py',
                    description='Generate iCalendar .ics file for astronomical events')
    parser.add_argument('-s', '--start_year', default=datetime.now().year, type=int, help='First year to include in calendar')
    parser.add_argument('-e', '--end_year', default=2099, type=int, help='Last year to include in calendar')
    args = parser.parse_args()
    if args.start_year > args.end_year:
        parser.error('start_year must be less than or equal to end_year')
    generate(args.start_year, args.end_year)

if __name__ == '__main__':
    main()
