import { defineConfig } from 'vitepress'

const base = (process.env.VITEPRESS_BASE_PATH ?? '').replace(/\/$/, '') + '/'

const nav = [
  { text: 'Walkthrough', link: '/first-exploration' },
  { text: 'REST API', link: '/api' },
  { text: 'Validation', link: '/validation' },
]

export default defineConfig({
  base,
  title: 'MapperStudio.jl',
  description: 'A local workbench for Mapper and topological data analysis in Julia.',
  srcExclude: ['**/superpowers/**', 'implementation-plan.md'],
  head: [['link', { rel: 'icon', href: `${base}logo.png` }]],
  themeConfig: {
    logo: { src: '/logo.png', width: 32, height: 32 },
    nav: [...nav, { text: 'JuliaTDA', link: 'https://juliatda.github.io/JuliaTDA.jl/dev/' }],
    sidebar: [{ text: 'MapperStudio', items: [{ text: 'Install and start', link: '/#install-and-start' }, ...nav] }],
    outline: [2, 3],
    search: { provider: 'local' },
    editLink: { pattern: 'https://github.com/JuliaTDA/MapperStudio.jl/edit/main/docs/:path' },
    socialLinks: [{ icon: 'github', link: 'https://github.com/JuliaTDA/MapperStudio.jl' }],
    footer: { message: 'Part of the JuliaTDA ecosystem' },
  },
})
