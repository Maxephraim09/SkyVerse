const fs = require('fs');
const path = require('path');

/**
 * Convert NABRE Bible dataset from nested format to flat format
 * Reads the nested structure and creates a flat array with sequential IDs
 */

const inputPath = path.join(__dirname, 'assets/data/eng-bible-dataset/generated_data/nabre.json');
const outputPath = path.join(__dirname, 'assets/data/bible.json');

console.log('Starting Bible dataset conversion...');
console.log(`Reading from: ${inputPath}`);

try {
  // Read the source file
  const nabreData = JSON.parse(fs.readFileSync(inputPath, 'utf8'));
  
  const flatVerses = [];
  let verseId = 1;
  
  // Flatten the nested structure
  nabreData.forEach((book) => {
    const bookName = book.book;
    
    book.chapters.forEach((chapter) => {
      const chapterNum = chapter.chapter;
      
      chapter.verses.forEach((verse) => {
        flatVerses.push({
          id: verseId++,
          book: bookName,
          chapter: chapterNum,
          verse: verse.verse,
          text: verse.text
        });
      });
    });
  });
  
  // Write the flat array to output file
  fs.writeFileSync(outputPath, JSON.stringify(flatVerses, null, 2), 'utf8');
  
  console.log(`✓ Successfully converted Bible dataset`);
  console.log(`✓ Total verses: ${flatVerses.length}`);
  console.log(`✓ Output saved to: ${outputPath}`);
  
  // Print sample
  console.log('\nSample verses:');
  console.log('First verse:', JSON.stringify(flatVerses[0], null, 2));
  console.log('John 3:16:', JSON.stringify(
    flatVerses.find(v => v.book === 'John' && v.chapter === 3 && v.verse === 16),
    null,
    2
  ));
  
} catch (error) {
  console.error('Error converting Bible dataset:', error.message);
  process.exit(1);
}
