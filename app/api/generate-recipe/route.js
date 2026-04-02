import { NextResponse } from 'next/server';

export async function POST(request) {
 try {
  const { ingredients } = await request.json();

  // TODO: Real Implementation with Google Gemini
  // 1. Construct prompt: "Create a recipe using these ingredients: ${ingredients.join(', ')}..."
  // 2. Call Gemini API (e.g., gemini-pro model)
  // 3. Parse response into JSON structure

  // Mock Delay
  await new Promise(resolve => setTimeout(resolve, 2500));

  // Mock Response
  const mockRecipes = [
   {
    id: "1",
    title: "Classic Tomato Basil Pasta",
    description: "A simple yet delicious Italian classic using fresh ingredients.",
    time: "20 mins",
    calories: "450 kcal",
    difficulty: "Easy",
    ingredients: [
     "200g Pasta",
     "4 Ripe Tomatoes",
     "Fresh Basil Leaves",
     "2 cloves Garlic",
     "2 tbsp Olive Oil",
     "Salt & Pepper"
    ],
    steps: [
     "Boil a large pot of salted water and cook pasta according to package instructions.",
     "While pasta cooks, dice the tomatoes and mince the garlic.",
     "Heat olive oil in a pan over medium heat. Add garlic and sauté until fragrant (1 min).",
     "Add diced tomatoes to the pan. Cook for 5-7 minutes until they break down into a sauce.",
     "Drain pasta, reserving a splash of pasta water.",
     "Toss pasta with the tomato sauce and a splash of pasta water.",
     "Stir in fresh basil leaves and season with salt and pepper.",
     "Serve immediately with a drizzle of olive oil."
    ]
   },
   {
    id: "2",
    title: "Garlic Tomato Salad",
    description: "A refreshing side salad perfect for summer.",
    time: "10 mins",
    calories: "150 kcal",
    difficulty: "Very Easy",
    ingredients: [
     "4 Ripe Tomatoes",
     "Fresh Basil",
     "1 clove Garlic",
     "Olive Oil",
     "Balsamic Vinegar"
    ],
    steps: [
     "Slice tomatoes into wedges.",
     "Mince garlic very finely.",
     "Toss tomatoes with garlic, olive oil, and a splash of balsamic vinegar.",
     "Tear fresh basil leaves over the top.",
     "Season generously with salt and pepper."
    ]
   }
  ];

  return NextResponse.json({ recipes: mockRecipes });
 } catch (error) {
  console.error('Error generating recipe:', error);
  return NextResponse.json(
   { error: 'Failed to generate recipe' },
   { status: 500 }
  );
 }
}
