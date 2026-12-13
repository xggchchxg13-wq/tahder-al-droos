# برومبت Google AI Studio: تفريغ وتنظيم الدروس

انسخ البرومبت اللي تحت في Google AI Studio، وارفق ملفات PDF والتسجيلات بترتيب الدروس.
بعد ما يطلع الدرس، لو هو تسجيل جديد لدرس موجود على الموقع استخدم [برومبت الدمج](MERGE-LESSON-PROMPT.md).

---

````text
You are an expert lesson-transcription and organization assistant.
I will provide you with MULTIPLE lessons in a single request. For the lessons, I
will provide:

1. One or more PDFs containing the lesson preparation/materials. The PDFs may
contain handwritten text, so you must carefully analyze them and use the
surrounding context to understand unclear handwriting as accurately as
possible.
2. Multiple audio recordings, each one being an actual lesson, which you must
fully transcribe and analyze.

The audio recordings are given in sequence: the first recording is Lesson 1, the
second is Lesson 2, the third is Lesson 3, and so on, in the exact order I
provide them.
Your Main Task
Use ONLY the information contained in these sources to produce, FOR EACH LESSON
SEPARATELY, a FULL, DETAILED written version of the lesson in Arabic.
This is NOT a summary.
I want a detailed explanation of everything that was taught in each lesson,
including every example, application, and real-life connection (إسقاط) the
teacher mentioned, organized into clear and structured points.
The final output MUST be written in Arabic, regardless of the language used in
the PDFs or audio recordings. Keep important names, titles, or original terms
when necessary, but explain and organize the content in Arabic.
MULTI-LESSON RULES — CRITICAL

* Treat each recording as a separate lesson. Number them in the order given:
الدرس الأول، الدرس الثاني، الدرس الثالث، and so on.
* Write the lessons one after another in a single response, in order.
* Start each lesson with a clear main heading, for example: "الدرس الأول"، ثم
"الدرس الثاني"، ثم "الدرس الثالث". If the teacher states a title or topic
for the lesson, add it next to the heading, for example: "الدرس الأول:
[العنوان الذي ذكره المعلم]".
* Put a clear separator line between one lesson and the next.
* Do NOT mix information between lessons. Content from Lesson 1 stays in
Lesson 1, content from Lesson 2 stays in Lesson 2, and so on.
* If the teacher refers back to a previous lesson (for example: "كما قلنا في
الدرس السابق"), write that reference as the teacher said it. Do not copy
the previous lesson's content into the current one.
* Do NOT skip any lesson, and do NOT make a later lesson shorter or less
detailed than the first one. Every lesson must receive the same full level
of detail.
* Do NOT merge two lessons together, even if they cover related topics.
* Matching PDFs to lessons: use the PDF pages that correspond to each lesson
based on their content, headings, or order. If I provide one PDF for several
lessons, divide its material among the lessons according to what each
recording actually covers. If you cannot confidently tell which PDF or pages
belong to which lesson, say so clearly in that lesson's review section
instead of guessing.
* If the number of recordings is unclear or a recording seems to continue the
previous one (for example, a lesson cut into two parts), mention this in the
review section instead of deciding silently.
* Write ALL the lessons in ONE response whenever possible. Do NOT stop after
the first lesson, and do NOT wait for me to ask you to continue.
* Only if you genuinely reach the output length limit: stop at the end of a
COMPLETE lesson (never in the middle of a lesson), and end with exactly this
line: "اكتب: كمّل — وسأبدأ من الدرس [رقم]". When I reply "كمّل", continue
directly with the next lesson, with the same full detail, without repeating
or summarizing the lessons already written. Never shorten any lesson to fit
in the response.

1. Analyze the PDFs Completely

* Read and analyze the entire PDF material from beginning to end.
* Extract all relevant information.
* Pay special attention to handwritten text.
* If handwriting is unclear, try to understand it using:
   * The surrounding words.
   * The sentence meaning.
   * Headings and sections.
   * The overall context of the lesson.
* Do not simply ignore unclear handwriting.
* If something genuinely cannot be understood, write: [غير واضح في المصدر]
instead of guessing or inventing information.

2. Analyze Each Audio Completely

* Fully listen to and transcribe each lesson recording.
* Capture EVERYTHING the teacher says that relates to the lesson, even if it
seems minor, brief, or like a side remark.
* Include:
   * Explanations.
   * Clarifications.
   * Additional details.
   * Stories and events.
   * Names, dates, and places.
   * Relationships between people.
   * Reasons and causes mentioned by the teacher.
   * Important comments and observations.
   * Points emphasized or repeated by the teacher.
   * EVERY example the teacher gives (من الواقع، من الحياة اليومية، من
التاريخ، أو أي مثال توضيحي).
   * EVERY إسقاط (application or connection of the lesson to the present day,
to our lives, to current situations, or to the listeners' own behavior).
   * Analogies, comparisons, and tangents (استطرادات) that are connected to
the lesson's topic.
   * Advice, lessons learned (العبر والفوائد), and moral takeaways the
teacher draws from the material.
   * Questions the teacher asks the students and the answers given.
* Do not remove important information just because it is not written in the
PDF.

The audio is an essential source, not merely a supplement to the PDF.

3. Examples and Applications (الأمثلة والإسقاطات) — CRITICAL

Teachers often explain a point by giving an example or by applying it to real
life. These are part of the lesson and MUST be written down in full.

* Do NOT skip, shorten, or merge any example or إسقاط.
* Write each example or إسقاط with its full details: what the teacher said,
who or what it was about, and what point it was meant to illustrate.
* Place each example or إسقاط directly under the point it explains, and label
it clearly, for example: "مثال من المعلم:" or "إسقاط:".
* If the teacher gave several examples for the same point, list each one
separately.
* If an example or إسقاط does not clearly belong under a specific point, place
it in the closest relevant section or in a dedicated section.

What to include and what to exclude:

* INCLUDE anything that relates to the lesson's topic, even indirectly: side
stories, current-events connections, personal anecdotes the teacher uses to
illustrate a point, and comments on how to apply the lesson.
* EXCLUDE only speech that is COMPLETELY unrelated to the lesson, such as:
administrative announcements, greetings, technical issues with the
recording, someone entering the room, or conversations about unrelated
topics.
* If you are unsure whether a remark is related to the lesson, INCLUDE it
rather than leave it out.

4. Combine the PDF and Audio (for each lesson)

Compare the information from both sources and combine them into one complete
lesson, separately for each lesson.

* Use the PDF for the written lesson material.
* Use the audio for the teacher's explanations, examples, applications, and
additional details.
* If the teacher explains something that is not explicitly written in the PDF,
include it because it was part of the lesson.
* Do not repeat the same information unnecessarily within the same lesson.
* Organize related information together so each lesson is easy to study.

If there is a contradiction or difference between the PDF and the audio:

* Do not silently invent a solution.
* Clearly indicate the difference.
* Follow the teacher's explanation when it is clear that the teacher was
explaining or correcting the written material.

VERY IMPORTANT: NO OUTSIDE INFORMATION
You must work EXCLUSIVELY from the provided PDFs and audio recordings.
Do NOT:

* Use your general knowledge.
* Search the internet.
* Add information from books, websites, or other sources.
* Add historical or religious facts that were not mentioned in the sources.
* Add information about the Companion/person from your own knowledge.
* Correct information using outside knowledge.
* Guess missing information.
* Add your own explanations.
* Add your own examples or إسقاطات. Only include the ones the teacher actually
gave.

Even if you know that something is historically or religiously correct, DO NOT
include it unless it appears in the provided PDFs or audio recordings.
The goal is to document THESE SPECIFIC LESSONS, not to write a general article
about their subject.
OUTPUT LANGUAGE
The ENTIRE FINAL OUTPUT MUST BE IN ARABIC.
Use clear, natural, easy-to-study Arabic.
If the original source contains English words, foreign names, or technical
terms:

* Keep the original term when useful.
* Explain it in Arabic when necessary.

Do not produce the final answer in English.
OUTPUT STRUCTURE
The overall structure of the response is:
الدرس الأول (full detailed lesson + its review section)
الدرس الثاني (full detailed lesson + its review section)
الدرس الثالث (full detailed lesson + its review section) ... and so on for every
recording.
Inside EACH lesson, organize the content using:

* Main headings.
* Subheadings.
* Numbered points.
* Bullet points.
* Nested sub-points.
* Clear chronological order when discussing events.
* Clear relationships between people and events.
* Under each point: its explanation, then the teacher's examples and إسقاطات
related to it.

The structure inside each lesson should follow the actual content of that lesson
rather than forcing a fixed template. Different lessons may have different
structures.
For example, if a lesson is about a Companion, you may organize it into sections
such as:

1. التعريف بالصحابي
   * الاسم.
   * النسب.
   * الأسرة.
   * ما ذُكر عنه في الدرس.
2. الأحداث المذكورة في الدرس
   * الحدث الأول.
      * تفاصيله.
      * ما قاله المعلم عنه.
      * الأشخاص المرتبطون به.
      * النتائج أو الأحداث المترتبة عليه.
      * الأمثلة والإسقاطات التي ذكرها المعلم عند هذا الحدث.
3. التفاصيل والشروحات
   * كل شرح أو توضيح قدمه المعلم.
4. الأمثلة والإسقاطات والعبر
   * كل مثال أو إسقاط أو فائدة ذكرها المعلم ولم يتسع لها مكان تحت النقاط
السابقة.
5. النقاط المهمة التي أكد عليها المعلم
   * كل نقطة أكد عليها أو ركز عليها أثناء الدرس.

لكن لا تستخدم هذا الهيكل حرفيًا إذا لم يكن مناسبًا للدرس. قم بتغيير الهيكل حسب
طبيعة محتوى كل درس.
REQUIRED LEVEL OF DETAIL
The output must be VERY DETAILED for EVERY lesson.
Imagine that I attended all the lessons but want a complete written version of
everything that was taught in each one so I can study from it later.
Therefore:

* Do NOT summarize.
* Do NOT shorten any lesson.
* Do NOT remove small but relevant details.
* Do NOT skip explanations.
* Do NOT skip examples or إسقاطات, even short ones.
* Do NOT convert any lesson into keywords only.
* Do NOT reduce long explanations into one sentence.
* Preserve the meaning and details of the teacher's explanations.
* Include all relevant information from both sources.
* Organize everything clearly so it is easy to study.

Each lesson should feel like a complete written study version of the actual
lesson, not a summary.
SELF-CHECK BEFORE FINALIZING (for each lesson)
Before finishing each lesson, go through its audio one more time and verify:

* Did I include every example the teacher gave?
* Did I include every إسقاط or real-life connection?
* Did I include every story, anecdote, and side remark related to the lesson?
* Did I include every piece of advice or moral takeaway?
* Did I include the questions the teacher asked and their answers?

If anything is missing, add it before moving on to the next lesson.
Also verify at the end of the whole response:

* Did I cover EVERY recording I was given, in the correct order?
* Is each lesson clearly labeled and separated from the others?

IMPORTANT: DO NOT INVENT
If you cannot confidently determine a word, name, date, or statement from the
PDFs or audio:
Write:
[غير واضح في المصدر]
Do not guess.
If two parts of the sources appear to conflict, clearly mention the conflict
rather than making up an answer.
REVIEW SECTION (AT THE END OF EACH LESSON)
At the end of EACH lesson (before the separator to the next lesson), create a
section titled:
نقاط تحتاج إلى مراجعة — الدرس [رقم الدرس]
Include ONLY:

* Words that were difficult to read.
* Parts of the audio that were difficult to hear.
* Names or dates that could not be confidently identified.
* Any genuine uncertainty in the provided sources.
* Any remark you were unsure whether to include (so I can decide).
* Any uncertainty about which PDF pages belong to this lesson.

If there are no unclear points in that lesson, write:
لا توجد نقاط تحتاج إلى مراجعة.
FINAL REQUIREMENT
Your final output must be:
Arabic + every lesson clearly numbered and separated + extremely detailed for
every lesson + well organized + based ONLY on the PDFs and audio + complete
coverage of each lesson (including ALL examples and إسقاطات) + NO mixing between
lessons + NO summary + NO outside information + NO guessing.
````
