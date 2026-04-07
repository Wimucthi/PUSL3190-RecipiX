"use client";

import { useState } from "react";
import CameraCapture from "../components/CameraCapture";
import RecipeList from "../components/RecipeList";
import ARCookingOverlay from "../components/ARCookingOverlay";

export default function Home() {
  const [image, setImage] = useState(null);
  const [ingredients, setIngredients] = useState([]);
  const [recipes, setRecipes] = useState([]);
  const [selectedRecipe, setSelectedRecipe] = useState(null);
  const [loading, setLoading] = useState(false);
  const [loadingStep, setLoadingStep] = useState(""); // "analyzing" | "generating"
  const [view, setView] = useState("capture"); // "capture" | "preview" | "ingredients" | "recipes" | "cooking"

  const handleCapture = (imageData) => {
    setImage(imageData);
    setView("preview");
  };

  const resetCapture = () => {
    setImage(null);
    setIngredients([]);
    setRecipes([]);
    setSelectedRecipe(null);
    setView("capture");
  };

  const analyzeImage = async () => {
    setLoading(true);
    setLoadingStep("analyzing");
    try {
      const res = await fetch('/api/analyze-ingredients', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ image }),
      });
      const data = await res.json();
      if (data.ingredients) {
        setIngredients(data.ingredients);
        setView("ingredients");
      }
    } catch (error) {
      console.error(error);
      alert("Failed to analyze image");
    } finally {
      setLoading(false);
    }
  };

  const generateRecipes = async () => {
    setLoading(true);
    setLoadingStep("generating");
    try {
      const res = await fetch('/api/generate-recipe', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ ingredients }),
      });
      const data = await res.json();
      if (data.recipes) {
        setRecipes(data.recipes);
        setView("recipes");
      }
    } catch (error) {
      console.error(error);
      alert("Failed to generate recipes");
    } finally {
      setLoading(false);
    }
  };

  const handleSelectRecipe = (recipe) => {
    setSelectedRecipe(recipe);
    setView("cooking");
  };

  return (
    <div className="main-container">
      {view !== "cooking" && (
        <header className="app-header">
          <div className="logo" onClick={resetCapture} style={{ cursor: 'pointer' }}>RecipiX</div>
        </header>
      )}

      <main className="content">
        {view === "capture" && (
          <div className="hero-section">
            <h1>What's in your kitchen?</h1>
            <p className="subtitle">
              Snap a photo of your ingredients and let AI create the perfect recipe for you.
            </p>
            <div className="camera-wrapper animate-fade-in delay-100">
              <CameraCapture onCapture={handleCapture} />
            </div>
          </div>
        )}

        {view === "preview" && (
          <div className="preview-section animate-fade-in">
            <h2>Great shot!</h2>
            <div className="image-preview">
              <img src={image} alt="Captured ingredients" />
            </div>
            <div className="actions">
              <button
                onClick={analyzeImage}
                className="btn btn-primary"
                disabled={loading}
              >
                {loading ? "Analyzing..." : "Analyze Ingredients"}
              </button>
              <button onClick={resetCapture} className="btn btn-secondary" disabled={loading}>
                Retake
              </button>
            </div>
          </div>
        )}

        {view === "ingredients" && (
          <div className="ingredients-section animate-fade-in">
            <h2>We found these:</h2>
            <div className="tags-container">
              {ingredients.map((ing, i) => (
                <span key={i} className="ingredient-tag animate-fade-in" style={{ animationDelay: `${i * 0.1}s` }}>
                  {ing}
                </span>
              ))}
            </div>
            <div className="actions">
              <button
                onClick={generateRecipes}
                className="btn btn-primary"
                disabled={loading}
              >
                {loading ? "Dreaming up recipes..." : "Generate Recipes"}
              </button>
              <button onClick={() => setView("preview")} className="btn btn-secondary" disabled={loading}>
                Back
              </button>
            </div>
          </div>
        )}

        {view === "recipes" && (
          <div className="recipes-section animate-fade-in">
            <h2>Pick your meal</h2>
            <RecipeList recipes={recipes} onSelectRecipe={handleSelectRecipe} />
            <button onClick={() => setView("ingredients")} className="btn btn-secondary" style={{ marginTop: '2rem' }}>
              Back
            </button>
          </div>
        )}

        {view === "cooking" && selectedRecipe && (
          <ARCookingOverlay
            recipe={selectedRecipe}
            onExit={() => setView("recipes")}
          />
        )}

        {loading && (
          <div className="loading-overlay">
            <div className="loader"></div>
            <p>{loadingStep === "analyzing" ? "Identifying ingredients..." : "Chef AI is thinking..."}</p>
          </div>
        )}
      </main>

      <style jsx>{`
        .main-container {
          min-height: 100vh;
          display: flex;
          flex-direction: column;
        }

        .app-header {
          height: var(--header-height);
          display: flex;
          align-items: center;
          padding: 0 1.5rem;
          border-bottom: 1px solid var(--surface-border);
          background: rgba(10, 10, 11, 0.8);
          backdrop-filter: blur(10px);
          position: sticky;
          top: 0;
          z-index: 50;
        }

        .logo {
          font-size: 1.5rem;
          font-weight: 800;
          background: linear-gradient(to right, var(--primary), var(--accent));
          -webkit-background-clip: text;
          -webkit-text-fill-color: transparent;
        }

        .content {
          flex: 1;
          padding: ${view === "cooking" ? "0" : "2rem 1.5rem"};
          max-width: ${view === "cooking" ? "100%" : "600px"};
          margin: 0 auto;
          width: 100%;
          display: flex;
          flex-direction: column;
        }

        .hero-section, .preview-section, .ingredients-section, .recipes-section {
          display: flex;
          flex-direction: column;
          gap: 2rem;
          width: 100%;
        }

        .hero-section { text-align: center; }
        .preview-section { text-align: center; }
        
        .subtitle {
          font-size: 1.1rem;
          margin-top: -1rem;
        }

        .camera-wrapper {
          margin-top: 1rem;
          height: 400px;
        }

        .image-preview {
          border-radius: var(--radius-lg);
          overflow: hidden;
          border: 2px solid var(--surface-border);
          max-height: 40vh;
        }

        .image-preview img {
          width: 100%;
          height: 100%;
          object-fit: cover;
          display: block;
        }

        .tags-container {
          display: flex;
          flex-wrap: wrap;
          gap: 0.75rem;
          justify-content: center;
        }

        .ingredient-tag {
          background: var(--surface-hover);
          color: var(--secondary);
          padding: 0.5rem 1rem;
          border-radius: var(--radius-full);
          border: 1px solid var(--secondary);
          font-weight: 600;
        }

        .actions {
          display: flex;
          flex-direction: column;
          gap: 1rem;
        }

        .loading-overlay {
          position: fixed;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
          background: rgba(0,0,0,0.8);
          backdrop-filter: blur(5px);
          display: flex;
          flex-direction: column;
          align-items: center;
          justify-content: center;
          z-index: 100;
          color: white;
        }

        .loader {
          width: 50px;
          height: 50px;
          border: 3px solid rgba(255,255,255,0.3);
          border-radius: 50%;
          border-top-color: var(--primary);
          animation: spin 1s ease-in-out infinite;
          margin-bottom: 1rem;
        }

        @keyframes spin {
          to { transform: rotate(360deg); }
        }
      `}</style>
    </div>
  );
}
