interface Lesson {

  subject: string;

  teacherInfo: string; // z.B. (Lz)

  time: string;

  room: string;

}

interface TimetableDay {

  weekday: string;

  date: string;

  lessons: Lesson[];

}

@Entry
@Component

struct UntisTimetable {

  // State für die aktuelle Uhrzeit (im unteren Kreis)

  @State currentTime: string = new Date().toLocaleTimeString('de-DE', { hour: '2-digit', minute: '2-digit' });
  @State dayDate: string = '';
  @State currentDayIndex: number = 0;
  @State currentLessonIndex: number = 0;



  @State timetableData: TimetableDay[] = [

    {

      weekday: 'Montag',

      date: '06.10.',

      lessons: [

        { subject: 'Englisch', teacherInfo: '(HK)', time: '07:45 - 09:20', room: 'R 206' },

        { subject: 'Deutsch', teacherInfo: '(D2)', time: '08:30 - 10:05', room: 'R 205' },

        { subject: 'Mathematik', teacherInfo: '(LKs)', time: '09:20 - 10:05', room: 'R 211' },

        { subject: 'Chemie', teacherInfo: '(chk)', time: '10:25 - 11:15', room: 'C5 115' },

        { subject: 'Physik', teacherInfo: '(Ph)', time: '14:15 - 15:50', room: 'Physikraum 322' },

        { subject: 'Sport', teacherInfo: '(SpA)', time: '16:00 - 17:35', room: 'Turnh.' },

      ]

    },

    { weekday: 'Dienstag', date: '07.10.', lessons: [ { subject: 'Wirtschaft', teacherInfo: '(WiN)', time: '07:45 - 09:20', room: 'Gz 223' }, { subject: 'Englisch', teacherInfo: '(srh)', time: '09:20 - 10:05', room: 'Iw 119' }, { subject: 'Geographie', teacherInfo: '(gns4)', time: '10:25 - 11:15', room: 'R 312' }, { subject: 'LTH', teacherInfo: '(Rbs)', time: '16:00 - 17:35', room: 'Aula' }, ] },

    { weekday: 'Mittwoch', date: '08.10.', lessons: [ { subject: 'Physik', teacherInfo: '(Ph)', time: '09:20 - 10:05', room: 'Lzm / Physikraum 322' }, { subject: 'Mathematik', teacherInfo: '(m)', time: '10:05 - 10:50', room: 'R 211' }, { subject: 'mu', teacherInfo: '(muN)', time: '10:05 - 10:50', room: 'A03' }, { subject: 'Kunst', teacherInfo: '(SKz)', time: '11:15 - 12:00', room: 'Kunstraum A02' }, ] },

    { weekday: 'Donnerstag', date: '09.10.', lessons: [ { subject: 'Geschichte', teacherInfo: '(g4)', time: '07:45 - 09:20', room: 'R 221' }, { subject: 'Deutsch-2', teacherInfo: '(D2)', time: '09:20 - 10:05', room: 'R 205' }, { subject: 'Inf1', teacherInfo: '(int1)', time: '11:15 - 13:00', room: 'Info R 216' }, { subject: 'Wirtschaft', teacherInfo: '(WiN)', time: '15:15 - 16:50', room: 'Gz 223' }, ] },

    { weekday: 'Freitag', date: '10.10.', lessons: [ { subject: 'Physik', teacherInfo: '(Ph)', time: '07:45 - 09:20', room: 'Lzm / Physikraum 322' }, { subject: 'Deutsch-2', teacherInfo: '(D2)', time: '08:30 - 10:05', room: 'R 205' }, { subject: 'Chemie', teacherInfo: '(chk)', time: '15:15 - 16:00', room: 'C5 115' }, ] },

  ];

  private timerId: number = -1;

   initializeCurrentDay(): void {
    const today = new Date();
    const dayOfWeek = today.getDay(); // 0 (So) bis 6 (Sa)
    let initialIndex: number;

    if (dayOfWeek >= 1 && dayOfWeek <= 5) {
          initialIndex = dayOfWeek - 1;
    } else {
           initialIndex = 0;
    }

    this.currentDayIndex = initialIndex;
        this.dayDate = this.timetableData[initialIndex].date;
  }

  aboutToAppear() {
    this.initializeCurrentDay(); // 🚨 Start mit dem aktuellen Tag
    this.findCurrentOrNextLessonIndex();
    this.startClock();
  }

  aboutToDisappear() {

    this.stopClock();
  }


  startClock() {

    this.timerId = setInterval(() => {

      this.currentTime = new Date().toLocaleTimeString('de-DE', { hour: '2-digit', minute: '2-digit' });

      this.findCurrentOrNextLessonIndex();

    }, 60000);

  }

  stopClock() {

    if (this.timerId !== -1) {

      clearInterval(this.timerId);

      this.timerId = -1;

    }
  }



  timeToMinutes(timeStr: string): number {

    const parts: string[] = timeStr.split(':');

    const h: number = Number(parts[0]);

    const m: number = Number(parts[1]);

    return h * 60 + m;

  }

   timeToDateString(date: Date): string {
    const day = date.getDate().toString().padStart(2, '0');
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    return `${day}.${month}.`;
  }


  findCurrentOrNextLessonIndex(): void {

    const now = new Date();

    const currentDayData = this.timetableData[this.currentDayIndex];

    if (!currentDayData || currentDayData.lessons.length === 0) {

      this.currentLessonIndex = 0;

      return;

    }


    const currentDayString = this.timeToDateString(now);
    const displayedDayString = currentDayData.date;

    if (currentDayString !== displayedDayString) {
       this.currentLessonIndex = 0;
      return;
    }


       const currentMinutes = now.getHours() * 60 + now.getMinutes();

    let bestIndex = -1;

    let earliestNextLessonDiff = Infinity;


    for (let i = 0; i < currentDayData.lessons.length; i++) {

      const lesson = currentDayData.lessons[i];

      const timeParts: string[] = lesson.time.split(' - ').map(s => s.trim());

      const startMinutes = this.timeToMinutes(timeParts[0]);

      const endMinutes = this.timeToMinutes(timeParts[1]);


      if (currentMinutes >= startMinutes && currentMinutes < endMinutes) {

        this.currentLessonIndex = i; // Aktuelle Stunde gefunden

        return;
      }


      if (currentMinutes < startMinutes) {

        const diff = startMinutes - currentMinutes;

        if (diff < earliestNextLessonDiff) {

          earliestNextLessonDiff = diff;

          bestIndex = i; // Nächste Stunde gefunden

        }

      }

    }

    if (bestIndex !== -1) {

      this.currentLessonIndex = bestIndex;

    } else {

         this.currentLessonIndex = currentDayData.lessons.length - 1;

    }

  }

  changeDay(direction: 'next' | 'prev'): void {

    let newIndex: number = this.currentDayIndex;

    if (direction === 'next') {

      newIndex = Math.min(this.currentDayIndex + 1, this.timetableData.length - 1);

    } else {

      newIndex = Math.max(this.currentDayIndex - 1, 0);

    }

    if (newIndex !== this.currentDayIndex) {

      this.currentDayIndex = newIndex;

      this.dayDate = this.timetableData[newIndex].date;

         this.findCurrentOrNextLessonIndex();

    }

  }



  build() {

    Stack() {

      Column() {


        Text(`${this.timetableData[this.currentDayIndex].weekday}`)

          .fontSize(22)

          .fontWeight(FontWeight.Bold)

          .fontColor(Color.Black)

          .margin({ top: 10, bottom: 0 })
          .alignSelf(ItemAlign.Center)


        Text(`${this.dayDate}`)

          .fontSize(16)

          .fontWeight(FontWeight.Normal)

          .fontColor(Color.Gray)

          .margin({ bottom: 10 })

          .alignSelf(ItemAlign.Center)

        Divider()

          .strokeWidth(1)

          .color('#DDDDDD')

          // Margin nach der Linie auf 0 gesetzt
          .margin({ bottom: 0 })


        List({ space: 8 }) {

          ForEach(this.timetableData[this.currentDayIndex].lessons, (lesson: Lesson, index: number) => {

            ListItem() {

              Column({ space: 4 }) {


                Text(`${lesson.subject}`)

                  .fontSize(22)

                  .fontWeight(index === this.currentLessonIndex ? FontWeight.Bold : FontWeight.Medium)

                  .fontColor(index === this.currentLessonIndex ? Color.Black : '#333333')

                  .alignSelf(ItemAlign.Start)


                Row({ space: 5 }) {

                  Text(`${lesson.time}`)

                    .fontSize(14)

                    .fontColor(index === this.currentLessonIndex ? Color.Orange : Color.Gray)

                  Text(`${lesson.teacherInfo}`)

                    .fontSize(14)

                    .fontColor('#AAAAAA')

                    .fontWeight(FontWeight.Lighter)

                }

                .alignSelf(ItemAlign.Start)

                Text(`${lesson.room}`)

                  .fontSize(18)

                  .fontWeight(FontWeight.Medium)

                  .fontColor(index === this.currentLessonIndex ? Color.Black : '#666666')

                  .margin({ top: 4 })

                  .alignSelf(ItemAlign.Start)

              }

              .width('100%')

              .padding(12)

              .backgroundColor(index === this.currentLessonIndex ? '#F0F0FF' : Color.Transparent)

              .borderRadius(10)

              .border({ width: index === this.currentLessonIndex ? 2 : 0, color: Color.Blue, radius: 10 })

            }

          })

        }
        .width('100%')
        .height('0vp')
        .layoutWeight(1)
        // Padding der List bleibt bei 0, damit sie bis zum Rand scrollt und oben an die Linie anschließt.
        .padding({ top: 0, bottom: 0 })
      }
      .zIndex(1)

      .height('100%')

      .width('100%')

      .padding({ top: 10, bottom: 0, left: 10, right: 10 })
      .backgroundColor(Color.White)
      Row() {
        // Linker Tag-Wechsel-Button
        Button('<')
          .onClick(() => this.changeDay('prev'))
          .width(40).height(40)
          .borderRadius(20)
          .backgroundColor(Color.Blue)
          .fontColor(Color.White)
          .fontSize(24)
          .opacity(0.8)
          .margin({ left: 5 })
          .hitTestBehavior(HitTestMode.Block)
        Blank()
        // Rechter Tag-Wechsel-Button
        Button('>')
          .onClick(() => this.changeDay('next'))
          .width(40).height(40)
          .borderRadius(20)
          .backgroundColor(Color.Blue)
          .fontColor(Color.White)
          .fontSize(24)
          .opacity(0.8)
          .margin({ right: 5 })
          .hitTestBehavior(HitTestMode.Block)
      }
      .hitTestBehavior(HitTestMode.Transparent)
      .width('100%')
      .height('100%')
      .align(Alignment.Center)
      .zIndex(3)

      Stack() {
        Text(this.currentTime)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
          .alignSelf(ItemAlign.Center)

      }
      .width('50vp').height('25vp')
      .borderRadius(25)
      .backgroundColor(Color.White)
      .border({ width: 2, color: Color.Gray })
      .align(Alignment.Bottom)
      .margin({ bottom: 10 })
      .zIndex(3)
      .offset({ x: 0, y: 100 })


    }
    .height('100%')
    .width('100%')
    .backgroundColor(Color.White)
  }
}