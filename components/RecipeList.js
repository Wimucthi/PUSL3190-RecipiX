export default function RecipeList({ recipes, onSelectRecipe }) {
 return (
  <div className="recipe-list">
   {recipes.map((recipe, index) => (
    <div
     key={recipe.id}
     className={`recipe-card animate-fade-in delay-${(index + 1) * 100}`}
     onClick={() => onSelectRecipe(recipe)}
    >
     <div className="card-content">
      <div className="card-header">
       <h3>{recipe.title}</h3>
       <span className="badge">{recipe.time}</span>
      </div>
      <p className="description">{recipe.description}</p>
      <div className="meta">
       <span>🔥 {recipe.calories}</span>
       <span>👨‍🍳 {recipe.difficulty}</span>
      </div>
     </div>
     <div className="card-action">
      <button className="btn btn-sm btn-primary">Start Cooking</button>
     </div>
    </div>
   ))}

   <style jsx>{`
        .recipe-list {
          display: flex;
          flex-direction: column;
          gap: 1rem;
          width: 100%;
        }

        .recipe-card {
          background: var(--surface);
          border: 1px solid var(--surface-border);
          border-radius: var(--radius-lg);
          padding: 1.5rem;
          cursor: pointer;
          transition: all 0.3s ease;
          display: flex;
          flex-direction: column;
          gap: 1rem;
          position: relative;
          overflow: hidden;
        }

        .recipe-card:hover {
          border-color: var(--primary);
          transform: translateY(-2px);
          box-shadow: 0 10px 30px -10px rgba(0,0,0,0.5);
        }

        .recipe-card::before {
          content: '';
          position: absolute;
          top: 0;
          left: 0;
          width: 4px;
          height: 100%;
          background: var(--primary);
          opacity: 0;
          transition: opacity 0.3s;
        }

        .recipe-card:hover::before {
          opacity: 1;
        }

        .card-header {
          display: flex;
          justify-content: space-between;
          align-items: flex-start;
          gap: 1rem;
        }

        .card-header h3 {
          font-size: 1.25rem;
          margin: 0;
          color: var(--foreground);
        }

        .badge {
          background: var(--surface-hover);
          padding: 0.25rem 0.75rem;
          border-radius: var(--radius-full);
          font-size: 0.875rem;
          color: var(--accent);
          font-weight: 600;
          white-space: nowrap;
        }

        .description {
          font-size: 0.95rem;
          color: #a1a1aa;
          margin: 0;
        }

        .meta {
          display: flex;
          gap: 1rem;
          font-size: 0.875rem;
          color: #71717a;
        }

        .card-action {
          margin-top: auto;
          display: flex;
          justify-content: flex-end;
        }

        .btn-sm {
          padding: 0.5rem 1rem;
          font-size: 0.875rem;
        }
      `}</style>
  </div>
 );
}
