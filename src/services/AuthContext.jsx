import { createContext, useContext } from 'react'
import { usePersistentState } from '../hooks/usePersistentState'

const AuthContext = createContext(null)

export function AuthProvider({ children }) {
  const [authenticated, setAuthenticated] = usePersistentState('ceresgo.authenticated', true)
  return <AuthContext.Provider value={{ authenticated, login: () => setAuthenticated(true), logout: () => setAuthenticated(false) }}>{children}</AuthContext.Provider>
}

// eslint-disable-next-line react-refresh/only-export-components
export function useAuth() {
  const context = useContext(AuthContext)
  if (!context) throw new Error('useAuth must be used within AuthProvider')
  return context
}
