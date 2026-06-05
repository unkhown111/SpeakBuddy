const fs = require('fs');

const topics = [
  {id: 2, name: "Introductions I"}, {id: 3, name: "Introductions II"}, {id: 4, name: "Who is She?"}, {id: 5, name: "Everyday Things"},
  {id: 6, name: "Get to Know You"}, {id: 7, name: "Family"}, {id: 9, name: "Free Time"}, {id: 10, name: "Going Out"},
  {id: 11, name: "Daily Habits"}, {id: 12, name: "What Are You Doing?"}, {id: 13, name: "Yesterdays Story"}, {id: 14, name: "Summer Plans"},
  {id: 15, name: "Holidays"}, {id: 16, name: "Future Plans"}, {id: 17, name: "Formal or Casual"}, {id: 18, name: "A Busy Week"},
  {id: 20, name: "Phone Etiquette"}, {id: 21, name: "Favorite Movies"}, {id: 22, name: "Social Media"}, {id: 23, name: "I Wish I Knew"},
  {id: 24, name: "Narrative Tenses"}, {id: 25, name: "Job Opportunities"}, {id: 26, name: "Household Chores"}, {id: 27, name: "Travel Plans"},
  {id: 28, name: "Making Choices"}, {id: 29, name: "Catching Up"}, {id: 30, name: "Weekend Getaway"}, {id: 31, name: "Thats So True"},
  {id: 32, name: "Convince Me"}, {id: 33, name: "The Art of Small Talk"}, {id: 34, name: "Travel Mishaps"}, {id: 35, name: "Office Drama"}
];

let sql = "USE speakbuddi;\n\n";

topics.forEach(t => {
  sql += `-- Words for Topic ${t.id}: ${t.name}\n`;
  sql += `INSERT INTO topic_word (topic_id, word, phonetic, part_of_speech, definition_vi, definition_en, example_en, example_vi, order_index) VALUES\n`;
  
  for(let i=1; i<=6; i++) {
    const isLast = i === 6;
    sql += `(${t.id}, 'word${i}_${t.id}', '/wɜːd/', 'noun', 'Từ vựng ${i} của ${t.name}', 'Word ${i} of ${t.name}', 'This is an example for word ${i}.', 'Đây là ví dụ cho từ ${i}.', ${i})${isLast ? ';' : ','}\n`;
  }
  sql += "\n";
});

fs.writeFileSync('seed_missing_words.sql', sql);
console.log("SQL file generated.");
