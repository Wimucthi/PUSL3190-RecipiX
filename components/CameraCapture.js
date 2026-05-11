"use client";

import { useRef, useState, useEffect } from "react";

export default function CameraCapture({ onCapture }) {
  const videoRef = useRef(null);
  const canvasRef = useRef(null);
  const [stream, setStream] = useState(null);
  const [error, setError] = useState(null);
  const [isStreaming, setIsStreaming] = useState(false);

  const startCamera = async () => {
    try {
      // Try back camera first
      const mediaStream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "environment" },
      });
      setStream(mediaStream);
      if (videoRef.current) {
        videoRef.current.srcObject = mediaStream;
      }
      setIsStreaming(true);
      setError(null);
    } catch (err) {
      console.warn("Back camera failed, trying default...", err);
      try {
        // Fallback to any available camera
        const mediaStream = await navigator.mediaDevices.getUserMedia({
          video: true,
        });
        setStream(mediaStream);
        if (videoRef.current) {
          videoRef.current.srcObject = mediaStream;
        }
        setIsStreaming(true);
        setError(null);
      } catch (fallbackErr) {
        console.error("Error accessing camera:", fallbackErr);
        if (fallbackErr.name === 'NotAllowedError') {
          setError("Camera permission denied. Please allow access in your browser settings.");
        } else if (fallbackErr.name === 'NotFoundError') {
          setError("No camera found on this device.");
        } else {
          setError("Could not access camera. Please upload an image instead.");
        }
      }
    }
  };

  const stopCamera = () => {
    if (stream) {
      stream.getTracks().forEach((track) => track.stop());
      setStream(null);
      setIsStreaming(false);
    }
  };
  const captureImage = () => {
    if (videoRef.current && canvasRef.current) {
      const video = videoRef.current;
      const canvas = canvasRef.current;

      // Set canvas dimensions to match video
      canvas.width = video.videoWidth;
      canvas.height = video.videoHeight;

      // Draw video frame to canvas
      const context = canvas.getContext("2d");
      context.drawImage(video, 0, 0, canvas.width, canvas.height);

      // Convert to data URL
      const imageDataUrl = canvas.toDataURL("image/jpeg");
      onCapture(imageDataUrl);
      stopCamera();
    }
  };

  const handleFileUpload = (e) => {
    const file = e.target.files[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        onCapture(reader.result);
      };
      reader.readAsDataURL(file);
    }
  };

  // Cleanup on unmount
  useEffect(() => {
    return () => {
      stopCamera();
    };
  }, []);

  return (
    <div className="camera-container">
      <div className="camera-view">
        {!isStreaming ? (
          <div className="camera-placeholder">
            <div className="placeholder-content">
              <p>Scan ingredients to start cooking</p>
              <button onClick={startCamera} className="btn btn-primary">
                Open Camera
              </button>
              <div className="divider">or</div>
              <label className="btn btn-secondary">
                Upload Photo
                <input
                  type="file"
                  accept="image/*"
                  onChange={handleFileUpload}
                  hidden
                />
              </label>
            </div>
          </div>
        ) : (
          <div className="video-wrapper">
            <video
              ref={videoRef}
              autoPlay
              playsInline
              muted
              className="video-feed"
            />
            <div className="camera-controls">
              <button onClick={captureImage} className="capture-btn" aria-label="Capture Photo">
                <div className="capture-inner"></div>
              </button>
              <button onClick={stopCamera} className="close-btn">
                ✕
              </button>
            </div>
          </div>
        )}
        {error && <p className="error-msg">{error}</p>}
      </div>
      <canvas ref={canvasRef} style={{ display: "none" }} />

      <style jsx>{`
        .camera-container {
          width: 100%;
          max-width: 100%;
          height: 100%;
          min-height: 400px;
          border-radius: var(--radius-lg);
          overflow: hidden;
          background: #000;
          position: relative;
          display: flex;
          flex-direction: column;
        }
        
        .camera-view {
          flex: 1;
          display: flex;
          align-items: center;
          justify-content: center;
          position: relative;
          width: 100%;
          height: 100%;
        }

        .camera-placeholder {
          width: 100%;
          height: 100%;
          display: flex;
          align-items: center;
          justify-content: center;
          background: var(--surface);
          border: 2px dashed var(--surface-border);
          border-radius: var(--radius-lg);
        }

        .placeholder-content {
          text-align: center;
          display: flex;
          flex-direction: column;
          gap: 1rem;
          padding: 2rem;
        }

        .divider {
          color: #52525b;
          font-size: 0.875rem;
        }

        .video-wrapper {
          width: 100%;
          height: 100%;
          position: relative;
          display: flex;
          justify-content: center;
          background: black;
        }

        .video-feed {
          width: 100%;
          height: 100%;
          object-fit: cover;
        }

        .camera-controls {
          position: absolute;
          bottom: 2rem;
          left: 0;
          width: 100%;
          display: flex;
          justify-content: center;
          align-items: center;
          z-index: 10;
        }

        .capture-btn {
          width: 70px;
          height: 70px;
          border-radius: 50%;
          background: rgba(255, 255, 255, 0.3);
          border: 2px solid white;
          display: flex;
          align-items: center;
          justify-content: center;
          cursor: pointer;
          transition: transform 0.2s;
        }

        .capture-btn:active {
          transform: scale(0.9);
        }

        .capture-inner {
          width: 54px;
          height: 54px;
          border-radius: 50%;
          background: white;
        }

        .close-btn {
          position: absolute;
          top: -80vh; /* Hacky positioning relative to bottom, better to use top: 1rem on wrapper */
          right: 1rem;
          background: rgba(0,0,0,0.5);
          color: white;
          border: none;
          width: 40px;
          height: 40px;
          border-radius: 50%;
          font-size: 1.2rem;
          cursor: pointer;
        }
        
        /* Fix close button position */
        .video-wrapper .close-btn {
          top: 1rem;
          right: 1rem;
          bottom: auto;
        }

        .error-msg {
          color: #ef4444;
          margin-top: 1rem;
          text-align: center;
        }
      `}</style>
    </div>
  );
}
