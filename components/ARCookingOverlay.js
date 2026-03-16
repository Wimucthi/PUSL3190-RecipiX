"use client";

import { useRef, useState, useEffect } from "react";

export default function ARCookingOverlay({ recipe, onExit }) {
  const videoRef = useRef(null);
  const [currentStep, setCurrentStep] = useState(0);
  const [isStreaming, setIsStreaming] = useState(false);

  const startCamera = async () => {
    try {
      // Try back camera first
      const mediaStream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "environment" },
      });
      if (videoRef.current) {
        videoRef.current.srcObject = mediaStream;
      }
      setIsStreaming(true);
    } catch (err) {
      console.warn("Back camera failed, trying default...", err);
      try {
        // Fallback to any available camera
        const mediaStream = await navigator.mediaDevices.getUserMedia({
          video: true,
        });
        if (videoRef.current) {
          videoRef.current.srcObject = mediaStream;
        }
        setIsStreaming(true);
      } catch (fallbackErr) {
        console.error("Error accessing camera:", fallbackErr);
        alert("Could not access camera. Please check permissions or try a different device.");
      }
    }
  };

  useEffect(() => {
    startCamera();
    return () => stopCamera();
  }, []);

  const stopCamera = () => {
    if (videoRef.current && videoRef.current.srcObject) {
      videoRef.current.srcObject.getTracks().forEach((track) => track.stop());
    }
  };

  const nextStep = () => {
    if (currentStep < recipe.steps.length - 1) {
      setCurrentStep(currentStep + 1);
    }
  };

  const prevStep = () => {
    if (currentStep > 0) {
      setCurrentStep(currentStep - 1);
    }
  };

  const progress = ((currentStep + 1) / recipe.steps.length) * 100;

  return (
    <div className="ar-container">
      <video
        ref={videoRef}
        autoPlay
        playsInline
        muted
        className="ar-video"
      />

      <div className="ar-overlay">
        <div className="ar-header">
          <button onClick={onExit} className="btn-icon">✕</button>
          <div className="step-indicator">
            Step {currentStep + 1} of {recipe.steps.length}
          </div>
        </div>

        <div className="ar-hud">
          <div className="progress-bar">
            <div className="progress-fill" style={{ width: `${progress}%` }}></div>
          </div>

          <div className="instruction-card glass-panel">
            <p className="instruction-text">{recipe.steps[currentStep]}</p>

            <div className="controls">
              <button
                onClick={prevStep}
                className="btn btn-secondary btn-sm"
                disabled={currentStep === 0}
              >
                Previous
              </button>

              {currentStep < recipe.steps.length - 1 ? (
                <button onClick={nextStep} className="btn btn-primary btn-sm">
                  Next Step
                </button>
              ) : (
                <button onClick={onExit} className="btn btn-success btn-sm">
                  Finish Cooking!
                </button>
              )}
            </div>
          </div>
        </div>
      </div>

      <style jsx>{`
        .ar-container {
          position: fixed;
          top: 0;
          left: 0;
          width: 100vw;
          height: 100vh;
          background: black;
          z-index: 100;
          overflow: hidden;
        }

        .ar-video {
          width: 100%;
          height: 100%;
          object-fit: cover;
        }

        .ar-overlay {
          position: absolute;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
          display: flex;
          flex-direction: column;
          justify-content: space-between;
          pointer-events: none; /* Let clicks pass through to video if needed, but we need buttons to work */
        }

        .ar-overlay > * {
          pointer-events: auto;
        }

        .ar-header {
          padding: 1.5rem;
          display: flex;
          justify-content: space-between;
          align-items: center;
          background: linear-gradient(to bottom, rgba(0,0,0,0.7), transparent);
        }

        .btn-icon {
          background: rgba(255,255,255,0.2);
          border: none;
          color: white;
          width: 40px;
          height: 40px;
          border-radius: 50%;
          font-size: 1.2rem;
          cursor: pointer;
          backdrop-filter: blur(5px);
        }

        .step-indicator {
          background: rgba(0,0,0,0.5);
          padding: 0.5rem 1rem;
          border-radius: var(--radius-full);
          font-weight: 600;
          backdrop-filter: blur(5px);
        }

        .ar-hud {
          padding: 1.5rem;
          padding-bottom: 3rem;
          background: linear-gradient(to top, rgba(0,0,0,0.8), transparent);
          display: flex;
          flex-direction: column;
          gap: 1rem;
        }

        .progress-bar {
          width: 100%;
          height: 4px;
          background: rgba(255,255,255,0.2);
          border-radius: 2px;
          overflow: hidden;
        }

        .progress-fill {
          height: 100%;
          background: var(--primary);
          transition: width 0.3s ease;
        }

        .instruction-card {
          padding: 1.5rem;
          border-radius: var(--radius-lg);
          display: flex;
          flex-direction: column;
          gap: 1.5rem;
        }

        .instruction-text {
          font-size: 1.1rem;
          color: white;
          font-weight: 500;
          line-height: 1.5;
        }

        .controls {
          display: flex;
          justify-content: space-between;
          gap: 1rem;
        }

        .btn-sm {
          flex: 1;
          padding: 0.75rem;
        }

        .btn-success {
          background: var(--secondary);
          color: white;
          border: none;
          border-radius: var(--radius-full);
          font-weight: 600;
          flex: 1;
          padding: 0.75rem;
          cursor: pointer;
        }
      `}</style>
    </div>
  );
}
