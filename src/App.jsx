
import React from 'react';

export default function App() {
  return (
    <div style={{
      minHeight: '100vh',
      background: '#fff0f5',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'Arial, sans-serif',
      textAlign: 'center'
    }}>
      <h1 style={{color: '#e91e63', fontSize: '48px'}}>
        ❤️ SPARK
      </h1>
      <h2>Find Your Connection</h2>
      <p>Meet people. Make connections. Find your Spark.</p>
      <button style={{
        background: '#e91e63',
        color: 'white',
        border: 'none',
        padding: '14px 35px',
        borderRadius: '25px',
        fontSize: '18px'
      }}>
        Get Started
      </button>
    </div>
  );
}
