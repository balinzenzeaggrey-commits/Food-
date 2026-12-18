import type { Metadata } from "next";
import "./globals.css";
import { Shell } from "@/components/Site";
export const metadata: Metadata = {title:"Balmart — Your marketplace, reimagined.",description:"Discover products, services and opportunities across Uganda."};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body><Shell>{children}</Shell></body></html>}
