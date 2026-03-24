using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TennisTournamentAPIs.Data;
using TennisTournamentAPIs.Models;
using TennisTournamentAPIs.Models.DTOs;

namespace TennisTournamentAPIs.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class OfficialController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public OfficialController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/official
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Official>>> GetOfficials()
        {
            return await _context.Officials.ToListAsync();
        }

        // GET: api/official/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Official>> GetOfficial(int id)
        {
            var official = await _context.Officials.FindAsync(id);
            if (official == null)
                return NotFound();
            return official;
        }

        // POST: api/official
        [HttpPost]
        public async Task<ActionResult<Official>> CreateOfficial(OfficialDto dto)
        {
            var official = new Official
            {
                FirstName = dto.FirstName,
                LastName = dto.LastName,
                Email = dto.Email,
                Phone = dto.Phone,
                Role = dto.Role,
                Certification = dto.Certification,
                IsActive = true,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.Officials.Add(official);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetOfficial), new { id = official.OfficialId }, official);
        }

        // PUT: api/official/5
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateOfficial(int id, OfficialDto dto)
        {
            var official = await _context.Officials.FindAsync(id);
            if (official == null)
                return NotFound();

            official.FirstName = dto.FirstName;
            official.LastName = dto.LastName;
            official.Email = dto.Email;
            official.Phone = dto.Phone;
            official.Role = dto.Role;
            official.Certification = dto.Certification;
            official.UpdatedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();
            return NoContent();
        }

        // DELETE: api/official/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteOfficial(int id)
        {
            var official = await _context.Officials.FindAsync(id);
            if (official == null)
                return NotFound();

            _context.Officials.Remove(official);
            await _context.SaveChangesAsync();
            return NoContent();
        }
    }
}