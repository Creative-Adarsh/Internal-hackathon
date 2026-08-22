import { Test, TestingModule } from '@nestjs/testing';
import { FoundReportsService } from './found-reports.service';

describe('FoundReportsService', () => {
  let service: FoundReportsService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [FoundReportsService],
    }).compile();

    service = module.get<FoundReportsService>(FoundReportsService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
